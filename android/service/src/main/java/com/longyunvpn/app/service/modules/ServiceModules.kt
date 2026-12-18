package com.longyunvpn.app.service.modules

import android.app.Service
import com.longyunvpn.app.common.GlobalState
import kotlinx.coroutines.CoroutineExceptionHandler
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel

internal interface ServiceModule {
    fun start()

    fun stop()
}

internal class ServiceModules(private val service: Service) {
    private val exceptionHandler = CoroutineExceptionHandler { _, throwable ->
        GlobalState.log("ServiceModules coroutine error: $throwable")
    }
    private val notificationModule = NotificationModule(service)
    private var scope: CoroutineScope? = null
    private var modules = emptyList<ServiceModule>()
    private var networkObserveModule: NetworkObserveModule? = null

    @Synchronized
    fun ensureForeground() {
        notificationModule.ensureForeground()
    }

    @Synchronized
    fun start() {
        if (scope != null) return

        val nextScope = CoroutineScope(SupervisorJob() + Dispatchers.Default + exceptionHandler)
        notificationModule.attachScope(nextScope)
        val nextNetworkModule = NetworkObserveModule(service)
        val nextModules = listOf(
            notificationModule,
            nextNetworkModule,
            SuspendModule(service, nextScope),
        )
        val startedModules = mutableListOf<ServiceModule>()

        try {
            nextModules.forEach { module ->
                module.start()
                startedModules.add(module)
            }
            scope = nextScope
            modules = nextModules
            networkObserveModule = nextNetworkModule
        } catch (error: Throwable) {
            nextScope.cancel()
            startedModules.asReversed().forEach { module ->
                runCatching { module.stop() }
            }
            networkObserveModule = null
            throw error
        }
    }

    @Synchronized
    fun refreshUnderlyingNetwork() {
        networkObserveModule?.reapplyUnderlyingNetwork()
    }

    @Synchronized
    fun stop() {
        val currentScope = scope
        val currentModules = modules
        scope = null
        modules = emptyList()
        networkObserveModule = null

        currentScope?.cancel()
        if (currentModules.isNotEmpty()) {
            currentModules.asReversed().forEach { module ->
                runCatching { module.stop() }
            }
        } else {
            runCatching { notificationModule.stop() }
        }
    }
}
