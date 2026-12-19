pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.3.3" apply false
    id("org.jetbrains.kotlin.android") version "2.3.20" apply false
}


include(":app")
include(":core")
include(":service")
include(":common")

gradle.projectsLoaded {
    val repoRoot = rootProject.projectDir.parentFile.toPath().toAbsolutePath().normalize()
    val gradleProps = file("gradle.properties")
    val builtInKotlinDisabled = gradleProps.isFile &&
        gradleProps.readLines().any { it.trim() == "android.builtInKotlin=false" }
    rootProject.allprojects {
        val dirPath = projectDir.toPath().toAbsolutePath().normalize()
        if (!dirPath.startsWith(repoRoot)) {
            val buildFile = file("build.gradle")
            if (buildFile.isFile) {
                val text = buildFile.readText()
                var updated = text
                    .replace(
                        "getDefaultProguardFile('proguard-android.txt')",
                        "getDefaultProguardFile('proguard-android-optimize.txt')",
                    )
                    .replace(
                        "getDefaultProguardFile(\"proguard-android.txt\")",
                        "getDefaultProguardFile(\"proguard-android-optimize.txt\")",
                    )
                if (builtInKotlinDisabled) {
                    updated = updated.replace(
                        "def isAgp9OrAbove = com.android.Version.ANDROID_GRADLE_PLUGIN_VERSION.tokenize('.')[0].toInteger() >= 9",
                        "def isAgp9OrAbove = false",
                    )
                }
                if (updated != text) {
                    buildFile.writeText(updated)
                }
            }
        }
    }
}
