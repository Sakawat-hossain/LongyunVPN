package com.longyunvpn.app.packages

import android.Manifest
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.os.Build
import com.longyunvpn.app.models.InstalledPackage

internal class PackageResolver(
    private val packageManager: PackageManager,
    private val appPackageName: String,
) {
    fun getInstalledPackages(): List<InstalledPackage> = loadPackages()

    fun getChinaPackageNames(): List<String> = getInstalledPackages()
        .map { it.packageName }
        .filter(::isChinaPackage)

    private fun loadPackages(): List<InstalledPackage> {
        val launcher = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val activities = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            packageManager.queryIntentActivities(launcher, PackageManager.ResolveInfoFlags.of(0L))
        } else {
            @Suppress("DEPRECATION")
            packageManager.queryIntentActivities(launcher, 0)
        }
        return activities.asSequence()
            .mapNotNull { it.activityInfo?.packageName }
            .distinct()
            .mapNotNull { name ->
                try {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        packageManager.getPackageInfo(name, PackageManager.PackageInfoFlags.of(0L))
                    } else {
                        @Suppress("DEPRECATION")
                        packageManager.getPackageInfo(name, 0)
                    }
                } catch (_: PackageManager.NameNotFoundException) {
                    null // Removed while the chooser was opening.
                }
            }
            .filter { info ->
                info.packageName != appPackageName && info.packageName != ANDROID_PACKAGE_NAME
            }
            .map { info ->
                InstalledPackage(
                    packageName = info.packageName,
                    label = info.applicationInfo?.loadLabel(packageManager)?.toString()
                        ?: info.packageName,
                    system = info.applicationInfo?.let { applicationInfo ->
                        applicationInfo.flags and ApplicationInfo.FLAG_SYSTEM != 0
                    } == true,
                    internet = packageManager.checkPermission(Manifest.permission.INTERNET, info.packageName) == PackageManager.PERMISSION_GRANTED,
                    lastUpdateTime = info.lastUpdateTime,
                )
            }.toList()
    }

    private fun isChinaPackage(packageName: String): Boolean =
        !ChinaPackageMatcher.isSkipped(packageName) && ChinaPackageMatcher.matchesKnownPrefix(packageName)

    private companion object {
        const val ANDROID_PACKAGE_NAME = "android"
    }
}
