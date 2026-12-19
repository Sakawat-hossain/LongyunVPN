import org.jetbrains.kotlin.gradle.dsl.JvmTarget
import org.jetbrains.kotlin.gradle.dsl.KotlinAndroidProjectExtension
import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

// The published application id, shared by the android block below.
val applicationIdBase = "com.longyunvpn.app"

val localPropertiesFile = rootProject.file("local.properties")
val localProperties = Properties().apply {
    if (localPropertiesFile.exists()) {
        localPropertiesFile.inputStream().use { load(it) }
    }
}

val mStoreFile: File = file("keystore.jks")
val mStorePassword: String? = localProperties.getProperty("storePassword")
val mKeyAlias: String? = localProperties.getProperty("keyAlias")
val mKeyPassword: String? = localProperties.getProperty("keyPassword")
val isRelease =
    mStoreFile.exists() && mStorePassword != null && mKeyAlias != null && mKeyPassword != null


android {
    namespace = "com.longyunvpn.app"
    compileSdk = libs.versions.compileSdk.get().toInt()
    ndkVersion = libs.versions.ndkVersion.get()



    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        buildConfig = true
    }

    flavorDimensions += "distribution"
    productFlavors {
        create("direct") {
            dimension = "distribution"
            buildConfigField("boolean", "IS_PLAY_STORE", "false")
        }
        create("play") {
            dimension = "distribution"
            buildConfigField("boolean", "IS_PLAY_STORE", "true")
        }
    }

    defaultConfig {
        // Published application id (what the store / device sees). After the
        // com.follow.clash → com.longyunvpn.app migration the Kotlin namespace
        // matches this id.
        applicationId = applicationIdBase
        minSdk = flutter.minSdkVersion
        targetSdk = libs.versions.targetSdk.get().toInt()
        // LongyunVPN ships a plain semantic version (e.g. 1.0.1) with no Flutter
        // build suffix, matching the desktop build. Keep versionName identical
        // and derive a monotonic Android versionCode from it (1.0.1 -> 10001).
        versionName = flutter.versionName
        versionCode = flutter.versionName.split(".").let { parts ->
            (parts.getOrNull(0)?.toIntOrNull() ?: 1) * 10000 +
                (parts.getOrNull(1)?.toIntOrNull() ?: 0) * 100 +
                (parts.getOrNull(2)?.toIntOrNull() ?: 0)
        }
    }

    signingConfigs {
        if (isRelease) {
            create("release") {
                storeFile = mStoreFile
                storePassword = mStorePassword
                keyAlias = mKeyAlias
                keyPassword = mKeyPassword
            }
        }
    }

    packaging {
        jniLibs {
            useLegacyPackaging = true
        }
    }

    buildTypes {
        // Every variant publishes under the one application id. There is no
        // ".dev" suffix any more: one name, everywhere.
        //
        // The trade-off, worth knowing before you hit it: debug and unsigned
        // builds are debug-signed while releases are key-signed, and Android
        // refuses to update a package with a different signature. Swapping
        // between a locally-built app and an installed release now needs an
        // uninstall first, where the suffixed ids used to let both sit side by
        // side.
        debug {
            isMinifyEnabled = false
        }

        release {
            isMinifyEnabled = true
            isShrinkResources = true
            if (isRelease) {
                signingConfig = signingConfigs.getByName("release")
            } else {
                signingConfig = signingConfigs.getByName("debug")
            }

            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro"
            )
        }
    }
}

fun configureKotlin() {
    extensions.configure(KotlinAndroidProjectExtension::class.java) {
        compilerOptions {
            jvmTarget.set(JvmTarget.JVM_17)
        }
    }
}
if (extensions.findByName("kotlin") != null) {
    configureKotlin()
} else {
    plugins.withId("org.jetbrains.kotlin.android") { configureKotlin() }
}

flutter {
    source = "../.."
}


dependencies {
    implementation(project(":service"))
    implementation(project(":common"))
    implementation(project(":core"))
    implementation(libs.gson)
}
// Unit tests for the Android layer live under android/tests/<module> rather
// than each module's src/test. A second android/dependencies block is additive
// in the Kotlin DSL, so this sits apart from the release configuration above.
android {
    sourceSets {
        getByName("test").java.setSrcDirs(listOf("../tests/app"))
    }
}

androidComponents {
    onVariants(selector().withFlavor("distribution" to "play")) { variant ->
        variant.packaging.jniLibs.useLegacyPackaging.set(false)
    }
}

// Automatically inject PLAY_STORE=true when building the `play` flavor (so
// Android Studio's Generate Signed App Bundle -> playRelease gets the exact
// Play-compliant Dart configuration even without CLI --dart-define flags).
tasks.withType<com.flutter.gradle.tasks.FlutterTask>().configureEach {
    if (flavor == "play") {
        val playDefine = Base64.getEncoder()
            .encodeToString("PLAY_STORE=true".toByteArray(Charsets.UTF_8))
        val existing = dartDefines
            ?.split(",")
            ?.filter { it.isNotBlank() }
            ?.toMutableList()
            ?: mutableListOf()
        if (!existing.contains(playDefine)) {
            existing.add(playDefine)
        }
        dartDefines = existing.joinToString(",")
    }
}

dependencies {
    testImplementation(libs.junit)
    testImplementation(libs.kotlinx.coroutines.test)
}
