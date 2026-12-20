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
    rootProject.allprojects {
        val dirPath = projectDir.toPath().toAbsolutePath().normalize()
        if (!dirPath.startsWith(repoRoot)) {
            val buildFile = file("build.gradle")
            if (buildFile.isFile && buildFile.canWrite()) {
                val text = buildFile.readText()
                val updated = text
                    .replace(
                        "getDefaultProguardFile('proguard-android.txt')",
                        "getDefaultProguardFile('proguard-android-optimize.txt')",
                    )
                    .replace(
                        "getDefaultProguardFile(\"proguard-android.txt\")",
                        "getDefaultProguardFile(\"proguard-android-optimize.txt\")",
                    )
                if (updated != text) {
                    buildFile.writeText(updated)
                }
            }
        }
    }
}
