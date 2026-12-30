package com.longyunvpn.app

import com.longyunvpn.app.common.RunIntentArbiter
import com.longyunvpn.app.models.SharedState
import com.longyunvpn.app.service.models.NotificationParams
import com.longyunvpn.app.service.models.VpnOptions
import com.google.gson.Gson
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Deferred
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlin.coroutines.resume

enum class RunState {
    STARTED,
    STARTING,
    STOPPING,
    STOPPED,
}

internal typealias RunRequest = RunIntentArbiter.Token

internal const val MISSING_CONFIG_MESSAGE = "No configuration found."
internal const val INVALID_CONFIG_MESSAGE = "Invalid configuration."
internal const val VPN_PERMISSION_MESSAGE = "VPN permission required."
internal const val START_FAILED_MESSAGE = "Failed to start service."

/**
 * Serializes run intents onto the bound background service.
 *
 * Callers request a transition; the newest request always wins. Every step that outlives its own
 * suspension point re-checks [isCurrent] before it publishes anything, so a start that was overtaken
 * by a stop cannot report itself as started.
 */
internal class ServiceStateMachine(private val host: ServiceStateHost) {
    private val transitionLock = Mutex()
    private val startPreparationLock = Mutex()
    private val mutableRunState = MutableStateFlow(RunState.STOPPED)
    private val arbiter = RunIntentArbiter()

    @Volatile
    private var sharedState = SharedState()

    @Volatile
    private var pendingVpnPreparation: (() -> Unit)? = null

    @Volatile
    private var activeVpnOptions: VpnOptions? = null

    val runState = mutableRunState.asStateFlow()

    private val runTimeMillis: Long
        get() = host.runTimeMillis

    private fun publishRunState(state: RunState) {
        if (mutableRunState.value != state) {
            mutableRunState.value = state
            host.onRunStateChanged()
        }
    }

    // Android can recreate this process while the bound service is alive.
    // The first tile tap must respect that observed service as well as an
    // in-flight request (e.g. a start still waiting for VPN consent).
    private fun hasActiveOrRequestedService(): Boolean =
        isRunningRequested() || (runState.value == RunState.STARTED && runTimeMillis != 0L)

    suspend fun handleToggleAction() {
        if (hasActiveOrRequestedService()) {
            handleStopAction()
        } else {
            handleStartAction()
        }
    }

    suspend fun refresh(): Long = transitionLock.withLock {
        val current = runTimeMillis
        publishRunState(if (current == 0L) RunState.STOPPED else RunState.STARTED)
        current
    }

    fun captureRequestToken(): RunRequest = arbiter.current()

    /**
     * Settles the state after the bound service was lost. [token] is the request that was current
     * when the loss was observed, so a start that raced ahead of this callback keeps its intent.
     */
    suspend fun handleServiceLost(token: RunRequest) = transitionLock.withLock {
        if (runTimeMillis != 0L) {
            return@withLock
        }
        if (!arbiter.resetToStopped(token)) {
            return@withLock
        }
        activeVpnOptions = null
        publishRunState(RunState.STOPPED)
    }

    suspend fun handleStartAction(forceVpn: Boolean = false) {
        if (hasActiveOrRequestedService()) {
            return
        }
        val tile = host.tile()
        if (tile != null && !forceVpn) {
            tile.handleStart()
            return
        }
        loadPreferencesAndStart(forceVpn = forceVpn)
    }

    suspend fun handleStopAction() {
        if (!hasActiveOrRequestedService()) {
            return
        }
        val tile = host.tile()
        if (tile != null) {
            tile.handleStop()
            return
        }
        host.showToast(sharedState.stopTip)
        requestStop().await()
    }

    suspend fun handleVpnRevokeAction() {
        if (!host.isVpnServiceActive()) {
            return
        }
        // Always tear down native service state first so revoked bindings cannot
        // remain stuck STARTED if Dart's TileManager disagrees on isStart.
        requestStop().await()
        host.tile()?.handleStop()
    }

    fun requestStart(forceVpn: Boolean = false): Deferred<Boolean> {
        val request = createRequest(running = true)
        val result = CompletableDeferred<Boolean>()
        val launchRequest: (Boolean) -> Unit = { shouldStart ->
            if (!shouldStart) {
                fail(request)
                result.complete(false)
            } else {
                host.scope.launch {
                    result.complete(
                        runCatching { start(request, forceVpn = forceVpn) }
                            .onFailure { error ->
                                host.log("Unable to process service start request: $error")
                                fail(request)
                                reconcileStopped()
                            }
                            .getOrDefault(false),
                    )
                }
            }
        }
        val app = host.app()
        if (app != null) {
            app.requestNotificationPermission(launchRequest)
        } else {
            launchRequest(true)
        }
        return result
    }

    fun requestStop(): Deferred<Boolean> {
        val request = createRequest(running = false)
        val result = CompletableDeferred<Boolean>()
        host.scope.launch {
            result.complete(
                runCatching { stop(request) }
                    .onFailure { error ->
                        host.log("Unable to process service stop request: $error")
                    }
                    .getOrDefault(false),
            )
        }
        return result
    }

    fun syncSharedState(state: SharedState) {
        sharedState = state
        applySharedState()
    }

    private suspend fun loadPreferencesAndStart(forceVpn: Boolean = false) {
        sharedState = host.loadSharedState()
        if (sharedState.setupParams == null || sharedState.vpnOptions == null) {
            host.showToast(MISSING_CONFIG_MESSAGE)
            return
        }
        if (setupCore()) {
            if (!requestStart(forceVpn = forceVpn).await()) {
                host.showToast(START_FAILED_MESSAGE)
            }
        }
    }

    private fun applySharedState() {
        host.setCrashlytics(sharedState.crashlytics)
        host.updateNotificationParams(notificationParams(sharedState))
    }

    private suspend fun setupCore(): Boolean {
        if (!host.hasVpnDisclosureConsent()) return false
        applySharedState()
        host.showToast(sharedState.startTip)
        return host.quickSetup(
            initParams(host.homeDirPath, host.sdkInt, host.playDistribution),
            Gson().toJson(sharedState.setupParams),
        ).fold(
            onSuccess = { message ->
                if (message.isEmpty()) {
                    true
                } else {
                    host.log("Unable to set up core: $message")
                    showConfigError(message)
                    false
                }
            },
            onFailure = { error ->
                host.log("Unable to set up core: $error")
                showConfigError(error.message)
                false
            },
        )
    }

    private fun showConfigError(message: String?) {
        host.showToast(message?.takeIf { it.isNotBlank() } ?: INVALID_CONFIG_MESSAGE)
    }

    private suspend fun start(request: RunRequest, forceVpn: Boolean = false): Boolean = startPreparationLock.withLock {
        val started = runStart(request, forceVpn = forceVpn)
        if (!started) {
            reconcileStopped()
        }
        started
    }

    private suspend fun runStart(request: RunRequest, forceVpn: Boolean = false): Boolean {
        if (!isCurrent(request)) {
            return false
        }
        if (!host.hasVpnDisclosureConsent()) {
            fail(request)
            return false
        }
        val baseOptions = sharedState.vpnOptions
        if (baseOptions == null) {
            fail(request)
            return false
        }
        val options = if (forceVpn || host.playDistribution) baseOptions.copy(enable = true) else baseOptions
        if (!prepareVpn(options)) {
            if (host.app() == null && isCurrent(request)) {
                host.showToast(VPN_PERMISSION_MESSAGE)
            }
            fail(request)
            return false
        }
        if (!isCurrent(request)) {
            return false
        }

        return transitionLock.withLock transition@{
            if (!isCurrent(request)) {
                return@transition false
            }
            if (runTimeMillis != 0L &&
                host.isVpnServiceActive() == options.enable &&
                activeVpnOptions == options
            ) {
                publishRunState(RunState.STARTED)
                return@transition true
            }
            publishRunState(RunState.STARTING)
            val startedAtMillis = host.startService(options)
            if (startedAtMillis == 0L) {
                activeVpnOptions = null
                publishRunState(RunState.STOPPED)
                fail(request)
                return@transition false
            }
            activeVpnOptions = options
            if (!isCurrent(request)) {
                return@transition false
            }
            publishRunState(RunState.STARTED)
            true
        }
    }

    private suspend fun reconcileStopped() = transitionLock.withLock {
        if (isRunningRequested()) return@withLock
        if (runTimeMillis == 0L) {
            activeVpnOptions = null
            publishRunState(RunState.STOPPED)
            return@withLock
        }
        stopBoundService()
    }

    // Called with transitionLock held. A binder failure must not leave a
    // permanently disabled STOPPING tile, even if the service kept running.
    private suspend fun stopBoundService() {
        publishRunState(RunState.STOPPING)
        activeVpnOptions = null
        try {
            host.stopService()
        } finally {
            publishRunState(if (runTimeMillis == 0L) RunState.STOPPED else RunState.STARTED)
        }
    }

    private suspend fun stop(request: RunRequest): Boolean = transitionLock.withLock {
        if (!isCurrent(request)) {
            return@withLock false
        }
        abandonVpnPreparation()
        if (runState.value == RunState.STOPPED && runTimeMillis == 0L) {
            activeVpnOptions = null
            return@withLock true
        }
        stopBoundService()
        isCurrent(request) && runTimeMillis == 0L
    }

    private suspend fun prepareVpn(options: VpnOptions): Boolean {
        val app = host.app()
            ?: return !options.enable || host.isVpnPermissionGranted()
        return suspendCancellableCoroutine { continuation ->
            val callback: (Boolean) -> Unit = { granted ->
                pendingVpnPreparation = null
                if (continuation.isActive) {
                    continuation.resume(granted)
                }
            }
            pendingVpnPreparation = {
                app.cancelVpnPreparation(callback)
                callback(false)
            }
            continuation.invokeOnCancellation {
                pendingVpnPreparation = null
                app.cancelVpnPreparation(callback)
            }
            app.prepareVpn(options.enable, callback)
        }
    }

    private fun abandonVpnPreparation() {
        val abandon = pendingVpnPreparation ?: return
        pendingVpnPreparation = null
        abandon()
    }

    private fun createRequest(running: Boolean): RunRequest = arbiter.request(running)

    private fun isRunningRequested(): Boolean = arbiter.isRunningRequested

    private fun isCurrent(request: RunRequest): Boolean = arbiter.isCurrent(request)

    private fun fail(request: RunRequest) {
        arbiter.resetToStopped(request)
    }

    internal companion object {
        /**
         * The Core init payload. The key spelling is a cross-language contract with the Go wrapper,
         * not an implementation detail.
         */
        fun initParams(homeDirPath: String, sdkInt: Int, play: Boolean = false): String = Gson().toJson(
            mapOf(
                "home-dir" to homeDirPath,
                "version" to sdkInt,
                "play-store" to play,
            ),
        )

        fun notificationParams(state: SharedState): NotificationParams = NotificationParams(
            title = state.currentProfileName,
            stopText = state.stopText,
            onlyStatisticsProxy = state.onlyStatisticsProxy,
        )
    }
}
