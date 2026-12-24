import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android Gradle plugin.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile.exists()) {
        keystorePropertiesFile.inputStream().use { load(it) }
    }
}

fun signingValue(propertyName: String, environmentName: String): String? {
    return (keystoreProperties[propertyName] as String?)
        ?: System.getenv(environmentName)
}

val releaseStoreFile = signingValue("storeFile", "ANDROID_KEYSTORE_PATH")
val releaseStorePassword = signingValue(
    "storePassword",
    "ANDROID_KEYSTORE_PASSWORD",
)
val releaseKeyAlias = signingValue("keyAlias", "ANDROID_KEY_ALIAS")
val releaseKeyPassword = signingValue("keyPassword", "ANDROID_KEY_PASSWORD")
val isReleaseBuild = gradle.startParameter.taskNames.any {
    it.contains("release", ignoreCase = true)
}
val missingReleaseSigningValues = listOf(
    "ANDROID_KEYSTORE_PATH (or storeFile)" to releaseStoreFile,
    "ANDROID_KEYSTORE_PASSWORD (or storePassword)" to releaseStorePassword,
    "ANDROID_KEY_ALIAS (or keyAlias)" to releaseKeyAlias,
    "ANDROID_KEY_PASSWORD (or keyPassword)" to releaseKeyPassword,
).filter { (_, value) -> value.isNullOrBlank() }.map { (name, _) -> name }
val configuredReleaseStoreFile = releaseStoreFile
    ?.takeIf { it.isNotBlank() }
    ?.let(::file)

if (isReleaseBuild && missingReleaseSigningValues.isNotEmpty()) {
    throw GradleException(
        "Release builds require Android upload-key credentials. Missing: " +
            missingReleaseSigningValues.joinToString(),
    )
}
if (isReleaseBuild && configuredReleaseStoreFile?.isFile != true) {
    throw GradleException(
        "Release builds require a readable upload keystore at " +
            "ANDROID_KEYSTORE_PATH (or storeFile).",
    )
}

// Wear OS link. The Wearable Data Layer comes from Google Play Services
// (play-services-wearable); -Pendurain.wearable=false leaves it out (with
// Flutter: `flutter build apk --android-project-arg=endurain.wearable=false`).
// The watch link then reports "unsupported". Without it nothing else needs
// Google Play Services, so none is packaged: geolocator_android, which would
// bring play-services-location, catches the missing classes and reads the
// map's position from Android's LocationManager instead. CI checks that this
// build resolves no com.google.android.gms dependency.
val watchLinkEnabled =
    providers.gradleProperty("endurain.wearable").map { it.toBoolean() }.getOrElse(true)
val watchLinkSourceDir = if (watchLinkEnabled) "src/watchLinkPlay" else "src/watchLinkNone"
if (!watchLinkEnabled) {
    configurations.configureEach {
        exclude(group = "com.google.android.gms")
    }
}

android {
    namespace = "com.endurain.endurain"
    compileSdk = 37
    // API 37 has no plain SDK platform, only minor releases (37.0, 37.1).
    compileSdkMinor = 0
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.endurain.endurain"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            storeFile = configuredReleaseStoreFile
            storePassword = releaseStorePassword
            keyAlias = releaseKeyAlias
            keyPassword = releaseKeyPassword
        }
    }

    buildTypes {
        release {
            // Never publish a debug-signed artifact. The release task checks
            // required upload-key inputs before this variant is configured.
            signingConfig = signingConfigs.getByName("release")
            if (!watchLinkEnabled) {
                proguardFiles("proguard-no-play-services.pro")
            }
        }
    }

    // Lists the res/values-* languages (plus res/resources.properties' default)
    // as the app's supported locales, for Android 13+ per-app language settings.
    androidResources {
        generateLocaleConfig = true
    }

    testOptions {
        unitTests.isIncludeAndroidResources = true
    }

    sourceSets {
        getByName("main") {
            // Wire protocol and handoff store shared with the Wear OS app
            // (android/wear); the watch-only recording code stays out.
            kotlin.srcDir("../watch_shared/common/kotlin")
            kotlin.srcDir("$watchLinkSourceDir/kotlin")
        }
        if (watchLinkEnabled) {
            getByName("test") {
                kotlin.srcDir("src/testWatchLinkPlay/kotlin")
            }
        }
    }
}

flutter {
    source = "../.."
}

androidComponents {
    onVariants(selector().all()) { variant ->
        if (watchLinkEnabled) {
            variant.sources.manifests.addStaticManifestFile("$watchLinkSourceDir/AndroidManifest.xml")
        }
        val variantName = variant.name.replaceFirstChar { it.uppercaseChar() }
        tasks.matching {
            it.name == "package${variantName}UnitTestForUnitTest"
        }.configureEach {
            dependsOn("copyFlutterAssets$variantName")
        }
    }
}

dependencies {
    // Used by the native activity recorder service for notification/permission
    // helpers. Kept as an explicit dependency since plugin transitive deps are
    // not exposed to the app compile classpath.
    implementation(libs.androidx.core.ktx)
    // enableEdgeToEdge() for MainActivity and the Health Connect rationale.
    implementation(libs.androidx.activity)
    // Periodic background import of Health Connect workouts
    // (HealthBackgroundSyncWorker), run on the app's or a headless engine.
    implementation(libs.androidx.work.runtime)
    implementation(libs.kotlinx.coroutines.android)
    // Saves recordings to Health Connect (HealthWorkoutSaveChannel).
    implementation(libs.androidx.health.connect.client)

    if (watchLinkEnabled) {
        implementation(libs.play.services.wearable)
    }

    // JVM unit tests for the native activity-recorder models. `org.json` is
    // pulled in as a real implementation because the android.jar on the
    // unit-test classpath only ships non-functional stubs; the Android Gradle
    // Plugin orders it ahead of that stub jar for `testDebugUnitTest`.
    testImplementation(libs.junit)
    testImplementation(libs.org.json)
    testImplementation(libs.robolectric)
    testImplementation(libs.androidx.work.testing)
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}
