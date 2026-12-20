package com.longyunvpn.app.core

import android.net.InetAddresses
import android.os.Build
import java.net.InetAddress
import java.net.InetSocketAddress

object Core {
    private external fun startTun(
        fd: Int,
        cb: TunInterface,
        stack: String,
        address: String,
        dns: String,
    ): Boolean

    external fun forceGC()

    external fun updateDNS(
        dns: String,
    )

    private fun parseInetSocketAddress(address: String): InetSocketAddress {
        val trimmed = address.trim()
        val hostPart: String
        val portPart: String
        if (trimmed.startsWith("[")) {
            val closeBracket = trimmed.indexOf(']')
            require(closeBracket > 1) { "Invalid bracketed IPv6 address: $address" }
            hostPart = trimmed.substring(1, closeBracket)
            require(
                closeBracket + 1 < trimmed.length && trimmed[closeBracket + 1] == ':',
            ) { "Missing port in address: $address" }
            portPart = trimmed.substring(closeBracket + 2)
        } else {
            val lastColon = trimmed.lastIndexOf(':')
            require(lastColon > 0 && lastColon < trimmed.length - 1) {
                "Missing port in address: $address"
            }
            hostPart = trimmed.substring(0, lastColon)
            portPart = trimmed.substring(lastColon + 1)
        }
        val port = portPart.toIntOrNull()?.takeIf { it in 0..65535 }
            ?: throw IllegalArgumentException("Invalid port in address: $address")
        val cleanHost = hostPart.substringBefore('%')
        require(cleanHost.isNotEmpty()) { "Missing host in address: $address" }
        val inetAddress = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            InetAddresses.parseNumericAddress(cleanHost)
        } else {
            InetAddress.getByName(cleanHost)
        }
        return InetSocketAddress(inetAddress, port)
    }

    fun startTun(
        fd: Int,
        protect: (Int) -> Boolean,
        resolverProcess: (protocol: Int, source: InetSocketAddress, target: InetSocketAddress, uid: Int) -> String,
        stack: String,
        address: String,
        dns: String,
    ): Boolean {
        return startTun(
            fd,
            object : TunInterface {
                override fun protect(fd: Int): Boolean {
                    return protect(fd)
                }

                override fun resolverProcess(
                    protocol: Int,
                    source: String,
                    target: String,
                    uid: Int,
                ): String {
                    return resolverProcess(
                        protocol,
                        parseInetSocketAddress(source),
                        parseInetSocketAddress(target),
                        uid,
                    )
                }
            },
            stack,
            address,
            dns,
        )
    }

    external fun suspended(
        suspended: Boolean,
    )

    private external fun invokeAction(
        data: String,
        cb: InvokeInterface,
    )

    fun invokeAction(
        data: String,
        cb: (result: String?) -> Unit,
    ) {
        invokeAction(
            data,
            object : InvokeInterface {
                override fun onResult(result: String?) {
                    cb(result)
                }
            },
        )
    }

    private external fun setEventListener(cb: InvokeInterface?)

    fun updateEventListener(
        callback: ((result: String?) -> Unit)?,
    ) {
        if (callback == null) {
            setEventListener(null)
        } else {
            setEventListener(
                object : InvokeInterface {
                    override fun onResult(result: String?) {
                        callback(result)
                    }
                },
            )
        }
    }

    fun quickSetup(
        initParamsString: String,
        setupParamsString: String,
        callback: (result: String?) -> Unit,
    ) {
        quickSetup(
            initParamsString,
            setupParamsString,
            object : InvokeInterface {
                override fun onResult(result: String?) {
                    callback(result)
                }
            },
        )
    }

    private external fun quickSetup(
        initParamsString: String,
        setupParamsString: String,
        cb: InvokeInterface,
    )

    external fun stopTun()

    external fun getTraffic(onlyStatisticsProxy: Boolean): String

    external fun getTotalTraffic(onlyStatisticsProxy: Boolean): String

    init {
        System.loadLibrary("core")
    }
}
