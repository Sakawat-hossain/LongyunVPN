package com.longyunvpn.app.plugins

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Delivers a [MethodChannel.Result] on the main thread, which is where Flutter
 * requires it, from handlers that finish on a background dispatcher.
 *
 * Guarded by [replied] so accidental double-delivery turns into a no-op
 * instead of crashing with IllegalStateException ("Reply already submitted").
 */
internal class MainThreadResult(
    private val delegate: MethodChannel.Result,
) : MethodChannel.Result {
    private val replied = AtomicBoolean(false)

    override fun success(result: Any?) = post { delegate.success(result) }

    override fun error(code: String, message: String?, details: Any?) =
        post { delegate.error(code, message, details) }

    override fun notImplemented() = post { delegate.notImplemented() }

    private fun post(block: () -> Unit) {
        if (!replied.compareAndSet(false, true)) return
        if (Looper.myLooper() == Looper.getMainLooper()) {
            block()
        } else {
            mainHandler.post(block)
        }
    }

    private companion object {
        val mainHandler = Handler(Looper.getMainLooper())
    }
}
