import java.util.Properties

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val localProperties = Properties()
val localPropertiesFile = rootProject.file("local.properties")
if (localPropertiesFile.exists()) {
    localPropertiesFile.inputStream().use { localProperties.load(it) }
}

val secretsProperties = Properties()
val secretsFile = rootProject.file("secrets.properties")
if (secretsFile.exists()) {
    secretsFile.inputStream().use { secretsProperties.load(it) }
}

fun resolveMapsApiKey(): String {
    val fromSecrets = secretsProperties.getProperty("MAPS_API_KEY")?.trim().orEmpty()
    if (fromSecrets.isNotEmpty()) return fromSecrets
    val fromLocal = localProperties.getProperty("MAPS_API_KEY")?.trim().orEmpty()
    if (fromLocal.isNotEmpty()) return fromLocal
    return System.getenv("MAPS_API_KEY")?.trim().orEmpty()
}

val mapsApiKey = resolveMapsApiKey()
if (mapsApiKey.isEmpty()) {
    logger.warn(
        "MAPS_API_KEY is empty. Add it to android/secrets.properties or android/local.properties. " +
            "Google Maps tiles will not authenticate until a valid key is provided.",
    )
}

android {
    namespace = "com.innoitlabs.ridex.captain"
    // permission_handler_android requires SDK 37+
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.innoitlabs.ridex.captain"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["MAPS_API_KEY"] = mapsApiKey
    }

    buildTypes {
        release {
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
