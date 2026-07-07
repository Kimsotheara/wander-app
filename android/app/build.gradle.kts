import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val localProperties = Properties().apply {
    val file = rootProject.file("local.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

// Key/value pairs passed with `flutter run --dart-define=…` (base64-encoded,
// comma-separated), so a single flag configures both Dart and this manifest.
val dartDefines: Map<String, String> =
    (project.findProperty("dart-defines") as? String)
        ?.split(",")
        ?.filter { it.isNotBlank() }
        ?.mapNotNull { entry ->
            val decoded = String(Base64.getDecoder().decode(entry), Charsets.UTF_8)
            val index = decoded.indexOf('=')
            if (index > 0) decoded.take(index) to decoded.substring(index + 1) else null
        }
        ?.toMap()
        ?: emptyMap()

val mapsApiKey: String = dartDefines["MAPS_API_KEY"]
    ?: System.getenv("MAPS_API_KEY")
    ?: localProperties.getProperty("MAPS_API_KEY")
    ?: ""

android {
    namespace = "com.wander.wander"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.wander.wander"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["MAPS_API_KEY"] = mapsApiKey
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
