package com.longyunvpn.app.service

import android.content.ComponentCallbacks2
import android.content.Intent
import android.net.ConnectivityManager
import android.net.ProxyInfo
import android.os.Binder
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.ParcelFileDescriptor
import android.util.Log
import androidx.core.content.getSystemService
import com.longyunvpn.app.common.AccessControlMode
import com.longyunvpn.app.common.GlobalState
import com.longyunvpn.app.common.R as CommonR
import com.longyunvpn.app.core.Core
import com.longyunvpn.app.service.models.CIDR
import com.longyunvpn.app.service.models.VpnOptions
import com.longyunvpn.app.service.models.getIpv4RouteAddress
import com.longyunvpn.app.service.models.getIpv6RouteAddress
import com.longyunvpn.app.service.models.toCIDR
import com.longyunvpn.app.service.modules.ServiceModules
import java.net.InetSocketAddress
import java.util.concurrent.ConcurrentHashMap
import android.net.VpnService as SystemVpnService

class VpnService : SystemVpnService(), ManagedService {
    private val modules = ServiceModules(this)
    private val binder = LocalBinder()
    private val tunLock = Any()
    private val mainHandler = Handler(Looper.getMainLooper())
    private val alwaysOnWatchdog = Runnable {
        if (!tunRunning) {
            GlobalState.log("Always-on VPN timed out waiting for tunnel start; stopping service")
            stop()
        }
    }

    @Volatile
    private var tunRunning = false

    override fun onDestroy() {
        try {
            cleanup()
        } finally {
            super.onDestroy()
        }
    }

    private val connectivity by lazy {
        getSystemService<ConnectivityManager>()
    }
    private val uidPackageNameMap = ConcurrentHashMap<Int, String>()

    private fun resolverProcess(
        protocol: Int,
        source: InetSocketAddress,
        target: InetSocketAddress,
        uid: Int,
    ): String {
        val nextUid = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            runCatching {
                connectivity?.getConnectionOwnerUid(protocol, source, target) ?: -1
            }.getOrDefault(-1)
        } else {
            uid
        }
        if (nextUid == -1) {
            return ""
        }
        val cached = uidPackageNameMap[nextUid]
        if (cached != null) return cached
        val packageName = packageManager
            .getPackagesForUid(nextUid)
            ?.firstOrNull()
            ?.takeIf { it.isNotEmpty() }
            .orEmpty()
        return uidPackageNameMap.putIfAbsent(nextUid, packageName) ?: packageName
    }

    private val VpnOptions.tunAddress
        get(): String = buildString {
            append(IPV4_ADDRESS)
            if (ipv6) {
                append(",")
                append(IPV6_ADDRESS)
            }
        }

    private val VpnOptions.tunDns
        get(): String {
            if (dnsHijacking) {
                return NET_ANY
            }
            return buildString {
                append(DNS)
                if (ipv6) {
                    append(",")
                    append(DNS6)
                }
            }
        }

    override fun onTrimMemory(level: Int) {
        if (level >= ComponentCallbacks2.TRIM_MEMORY_RUNNING_LOW) {
            Core.forceGC()
        }
        super.onTrimMemory(level)
    }

    inner class LocalBinder : Binder() {
        val service: VpnService
            get() = this@VpnService
    }

    override fun onBind(intent: Intent): IBinder? =
        if (intent.action == SystemVpnService.SERVICE_INTERFACE) {
            super.onBind(intent)
        } else {
            binder
        }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // Android 12–16 requires startForeground() synchronously when Always-on VPN
        // starts the service via onStartCommand; otherwise the system throws
        // ForegroundServiceDidNotStartInTimeException after ~5 seconds.
        if (!tunRunning) {
            runCatching { modules.ensureForeground() }.onFailure { error ->
                GlobalState.log("Always-on VPN failed to enter foreground: $error")
                stopSelf()
                return START_NOT_STICKY
            }
            mainHandler.removeCallbacks(alwaysOnWatchdog)
            mainHandler.postDelayed(alwaysOnWatchdog, ALWAYS_ON_WATCHDOG_MILLIS)
        }
        notifyVpnStartRequested()
        return super.onStartCommand(intent, flags, startId)
    }

    override fun onRevoke() {
        stop()
        notifyVpnRevoked()
    }

    private fun handleStart(options: VpnOptions) {
        mainHandler.removeCallbacks(alwaysOnWatchdog)
        var tunPfd: ParcelFileDescriptor? = null
        synchronized(tunLock) {
            stopTunLocked()
            try {
                tunPfd = with(Builder()) {
                    addAddressAndRoutes(options)
                    addDnsServers(options)
                    setMtu(MTU)
                    configureAccessControl(options)
                    setSession(getString(CommonR.string.app_name))
                    setBlocking(false)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                        setMetered(false)
                    }
                    if (options.allowBypass) {
                        allowBypass()
                    }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q && options.systemProxy) {
                        GlobalState.log("Enable VPN HTTP proxy")
                        setHttpProxy(
                            ProxyInfo.buildDirectProxy(
                                LOCAL_HOST,
                                options.port,
                                options.bypassDomain,
                            ),
                        )
                    }
                    establish() ?: error("VPN establishment was rejected by the system")
                }
                val fd = tunPfd!!.detachFd()
                tunPfd = null
                val started = Core.startTun(
                    fd = fd,
                    protect = this::protect,
                    resolverProcess = this::resolverProcess,
                    stack = options.stack,
                    address = options.tunAddress,
                    dns = options.tunDns,
                )
                if (!started) {
                    error("Core failed to start TUN interface")
                }
                tunRunning = true
            } catch (error: Exception) {
                runCatching { tunPfd?.close() }
                stopTunLocked()
                throw error
            }
        }
    }

    private fun Builder.addAddressAndRoutes(options: VpnOptions) {
        val ipv4Address = IPV4_ADDRESS.toCIDR()
        addAddress(ipv4Address.address, ipv4Address.prefixLength)
        addRoutes(
            routes = options::getIpv4RouteAddress,
            fallbackAddress = NET_ANY,
            logTag = "addRoute4",
        )

        // Always assign a tunnel IPv6 address and route even when IPv6 proxy
        // support is off so dual-stack networks cannot leak native IPv6 outside
        // the VPN interface.
        try {
            val ipv6Address = IPV6_ADDRESS.toCIDR()
            addAddress(ipv6Address.address, ipv6Address.prefixLength)
            if (options.ipv6) {
                addRoutes(
                    routes = options::getIpv6RouteAddress,
                    fallbackAddress = NET_ANY6,
                    logTag = "addRoute6",
                )
            } else {
                addRoute(NET_ANY6, 0)
            }
        } catch (_: Exception) {
            GlobalState.log("IPv6 VPN address is not supported")
        }
    }

    private fun Builder.addRoutes(
        routes: () -> List<CIDR>,
        fallbackAddress: String,
        logTag: String,
    ) {
        val routeList = runCatching(routes).getOrElse { error ->
            GlobalState.log("$logTag parse error: $error")
            emptyList()
        }
        if (routeList.isEmpty()) {
            addRoute(fallbackAddress, 0)
            return
        }
        try {
            routeList.forEach { route ->
                Log.d(logTag, "address: ${route.address} prefixLength: ${route.prefixLength}")
                addRoute(route.address, route.prefixLength)
            }
        } catch (error: Exception) {
            GlobalState.log("$logTag addRoute error: $error")
            addRoute(fallbackAddress, 0)
        }
    }

    private fun Builder.addDnsServers(options: VpnOptions) {
        addDnsServer(DNS)
        if (options.ipv6 || options.dnsHijacking) {
            try {
                addDnsServer(DNS6)
            } catch (_: Exception) {
                // Ignore on IPv4-only kernels where IPv6 TUN isn't supported.
            }
        }
    }

    // Entries are added one at a time. Both calls throw NameNotFoundException
    // for a package that is no longer installed, and start() turns any exception
    // into a failed start - so a single stale entry in the user's app list used
    // to take the whole tunnel down, with nothing on screen to say why. Lists
    // outlive installs, and the launcher-only <queries> narrows what can be
    // resolved, so stale entries are expected rather than exceptional.
    private fun Builder.configureAccessControl(options: VpnOptions) {
        val accessControl = options.accessControlProps
        if (!accessControl.enable) return
        @Suppress("REDUNDANT_ELSE_IN_WHEN")
        when (accessControl.mode as AccessControlMode?) {
            AccessControlMode.ACCEPT_SELECTED -> {
                (accessControl.acceptList + packageName).forEach { name ->
                    addSkippingUninstalled(name) { addAllowedApplication(it) }
                }
            }

            AccessControlMode.REJECT_SELECTED -> {
                (accessControl.rejectList - packageName).forEach { name ->
                    addSkippingUninstalled(name) { addDisallowedApplication(it) }
                }
            }

            null -> {
                GlobalState.log("Access control: unknown mode, skipping")
            }
        }
    }

    private inline fun addSkippingUninstalled(name: String, add: (String) -> Unit) {
        try {
            add(name)
        } catch (_: android.content.pm.PackageManager.NameNotFoundException) {
            GlobalState.log("Access control: skipping uninstalled $name")
        }
    }

    override fun start() {
        try {
            modules.ensureForeground()
            handleStart(requireNotNull(ServiceConfig.vpnOptions) { "VPN options are missing" })
            modules.start()
            modules.refreshUnderlyingNetwork()
        } catch (error: Exception) {
            stop()
            throw error
        }
    }

    override fun stop() {
        try {
            cleanup()
        } finally {
            stopSelf()
        }
    }

    private fun cleanup() {
        mainHandler.removeCallbacks(alwaysOnWatchdog)
        try {
            modules.stop()
        } finally {
            stopTun()
        }
    }

    private fun stopTun() = synchronized(tunLock) {
        stopTunLocked()
    }

    private fun stopTunLocked() {
        if (tunRunning) {
            Core.stopTun()
            tunRunning = false
        }
    }

    companion object {
        private const val IPV4_ADDRESS = "172.19.0.1/30"
        private const val IPV6_ADDRESS = "fdfe:dcba:9876::1/126"
        private const val DNS = "172.19.0.2"
        private const val DNS6 = "fdfe:dcba:9876::2"
        private const val NET_ANY = "0.0.0.0"
        private const val NET_ANY6 = "::"
        private const val LOCAL_HOST = "127.0.0.1"
        private const val MTU = 9000
        private const val ALWAYS_ON_WATCHDOG_MILLIS = 15_000L
    }
}
