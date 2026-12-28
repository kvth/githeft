plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "io.github.kvth.githeft"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "io.github.kvth.githeft"
        // libgitheft.so is built against API 24 (scripts/build.sh go-android).
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Signed with the debug key, which scripts/build.sh keeps in a
            // podman volume so new builds install over old ones. Use a real
            // key for anything that is published.
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    // Only the ABIs built for (flutter build apk --target-platform, as
    // scripts/build.sh passes it). Flutter's plugin keeps all three, so
    // libgitheft.so and the plugins' libraries of the others came along.
    (project.findProperty("target-platform") as String?)?.let { platforms ->
        val abis = platforms.split(",").map {
            mapOf("android-arm" to "armeabi-v7a", "android-arm64" to "arm64-v8a", "android-x64" to "x86_64").getValue(it)
        }
        buildTypes.configureEach {
            ndk {
                abiFilters.clear()
                abiFilters += abis
            }
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // SyncWorker: syncing while the app is closed.
    implementation("androidx.work:work-runtime:2.11.2")
    // FilesProvider: files opened in other apps.
    implementation("androidx.core:core:1.13.1")
}
