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
        minSdk = libs.versions.minSdk.get().toInt()
        targetSdk = libs.versions.targetSdk.get().toInt()
        // LongyunVPN ships a plain semantic version (e.g. 1.6.5) with optional +build.
        // Strip pre-release/build suffixes before numeric parsing and use wider
        // multipliers so minor/patch >= 100 never collide and versionCode stays
        // strictly above prior Play (10605) and direct (11602) builds.
        versionName = flutter.versionName
        val cleanVersion = flutter.versionName.substringBefore("-").substringBefore("+")
        val vParts = cleanVersion.split(".")
        val vMajor = vParts.getOrNull(0)?.toIntOrNull() ?: 1
        val vMinor = vParts.getOrNull(1)?.toIntOrNull() ?: 0
        val vPatch = vParts.getOrNull(2)?.toIntOrNull() ?: 0
        val vBuild = flutter.versionCode.coerceIn(0, 99)
        require(vMinor in 0..99 && vPatch in 0..99) {
            "versionName minor/patch must be 0..99 (got ${flutter.versionName})"
        }
        versionCode = vMajor * 1_000_000 + vMinor * 10_000 + vPatch * 100 + vBuild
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
                logger.warn("WARNING: Release signing keystore/credentials missing; falling back to debug signing.")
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

// QR profile import is direct-only. Compile the Play variant without the
// scanner or its native ML Kit dependencies. Never edit Flutter's shared,
// generated plugin registration file, which direct builds still need.
configurations.configureEach {
    if (name.startsWith("play", ignoreCase = true)) {
        exclude(module = "mobile_scanner")
    }
}
abstract class PlayPluginRegistry : DefaultTask() {
    @get:InputFile abstract val original: RegularFileProperty
    @get:OutputDirectory abstract val destination: DirectoryProperty

    @TaskAction
    fun generate() {
        val output = destination.file("io/flutter/plugins/GeneratedPluginRegistrant.java").get().asFile
        val lines = original.get().asFile.readLines()
        check(lines.any { "SharedPreferencesPlugin" in it })
        output.parentFile.mkdirs()
        output.writeText(lines.filterNot { "mobile_scanner" in it }.joinToString("\n"))
    }
}
val flutterRegistrant = file("src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java")
androidComponents {
    onVariants(selector().withFlavor("distribution" to "play")) { variant ->
        val registry = tasks.register<PlayPluginRegistry>("${variant.name}PluginRegistry") {
            original.set(flutterRegistrant)
        }
        variant.sources.java?.addGeneratedSourceDirectory(registry, PlayPluginRegistry::destination)
    }
}
tasks.withType<JavaCompile>().configureEach {
    if (name.startsWith("compilePlay") && name.endsWith("JavaWithJavac")) {
        exclude { it.file == flutterRegistrant }
        doFirst {
            check(source.files.count { it.name == "GeneratedPluginRegistrant.java" } == 1) {
                "The Play build must compile exactly one Flutter plugin registry"
            }
        }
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
