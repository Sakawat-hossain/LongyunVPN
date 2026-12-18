package com.longyunvpn.app.service.models

import com.longyunvpn.app.common.AccessControlMode
import java.net.Inet4Address
import java.net.Inet6Address
import java.net.InetAddress

data class AccessControlProps(
    val enable: Boolean = false,
    val mode: AccessControlMode = AccessControlMode.REJECT_SELECTED,
    val acceptList: List<String> = emptyList(),
    val rejectList: List<String> = emptyList(),
)

data class VpnOptions(
    val enable: Boolean = true,
    val port: Int = 7890,
    val ipv6: Boolean = false,
    val dnsHijacking: Boolean = true,
    val accessControlProps: AccessControlProps = AccessControlProps(),
    val allowBypass: Boolean = true,
    val systemProxy: Boolean = true,
    val bypassDomain: List<String> = emptyList(),
    val stack: String = "gvisor",
    val routeAddress: List<String> = emptyList(),
)

data class CIDR(
    val address: InetAddress,
    val prefixLength: Int,
)

fun VpnOptions.getIpv4RouteAddress(): List<CIDR> = routeAddress
    .map(String::toCIDR)
    .filter { it.address is Inet4Address }

fun VpnOptions.getIpv6RouteAddress(): List<CIDR> = routeAddress
    .map(String::toCIDR)
    .filter { it.address is Inet6Address }

private val ipv4LiteralRegex = Regex("""^(\d{1,3}\.){3}\d{1,3}$""")
private val ipv6LiteralRegex = Regex("""^[0-9a-fA-F:.]+$""")

private fun isNumericIpLiteral(value: String): Boolean {
    if (value.isEmpty()) return false
    if (ipv4LiteralRegex.matches(value)) {
        return value.split('.').all { part ->
            part.toIntOrNull()?.let { it in 0..255 } == true
        }
    }
    return value.contains(':') && ipv6LiteralRegex.matches(value)
}

fun String.toCIDR(): CIDR {
    val parts = split("/")
    require(parts.size == 2) { "Invalid CIDR format: $this" }
    val ipAddress = parts[0].substringBefore('%')
    require(isNumericIpLiteral(ipAddress)) { "Invalid IP literal in CIDR: $ipAddress" }
    val prefixLength = parts[1].toIntOrNull()
        ?: throw IllegalArgumentException("Invalid prefix length: ${parts[1]}")

    val address = InetAddress.getByName(ipAddress)
    val maxPrefix = if (address.address.size == 4) 32 else 128
    require(prefixLength in 0..maxPrefix) {
        "Invalid prefix length $prefixLength for $ipAddress"
    }

    return CIDR(address, prefixLength)
}
