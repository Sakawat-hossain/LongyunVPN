package com.longyunvpn.app.models

import com.longyunvpn.app.service.models.VpnOptions
import com.google.gson.annotations.SerializedName

data class SharedState(
    val startTip: String = "Starting VPN...",
    val stopTip: String = "Stopping VPN...",
    // Legacy field kept as a permanent no-op after remote telemetry removal so older
    // SharedPreferences payloads decode cleanly without breaking AIDL compatibility.
    val crashlytics: Boolean = false,
    val currentProfileName: String = "LongyunVPN",
    val stopText: String = "Stop",
    val onlyStatisticsProxy: Boolean = false,
    val vpnOptions: VpnOptions? = null,
    val setupParams: SetupParams? = null,
)

data class SetupParams(
    @SerializedName("test-url")
    val testUrl: String = "",
    @SerializedName("selected-map")
    val selectedMap: Map<String, String> = emptyMap(),
    @SerializedName("block-quic")
    val blockQuic: Boolean = true,
)
