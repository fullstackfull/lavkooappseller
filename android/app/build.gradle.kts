import java.util.Properties
import java.io.FileInputStream



plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
}



val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

// `ORG_GRADLE_PROJECT_testSigning=true flutter build apk --release`: a release to try out, never for a store.
val isTestSigning = providers.gradleProperty("testSigning").orNull == "true"

if (!keystorePropertiesFile.exists() && !isTestSigning) {
    tasks.matching { it.name == "preReleaseBuild" }.configureEach {
        doFirst {
            throw GradleException(
                "android/key.properties is missing, so this release cannot be signed with the key of the shop. " +
                    "MIGRATION.md, 1.1, says how to make it. For a release only to try out: " +
                    "ORG_GRADLE_PROJECT_testSigning=true flutter build apk --release"
            )
        }
    }
}

android {
    namespace = "com.lavkoocosmeticsmanager.app"
    compileSdk = 36
    ndkVersion = "28.2.13676358"

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.lavkoocosmeticsmanager.app"
        multiDexEnabled = true
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = keystoreProperties["storeFile"]?.let { file(it as String)}
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }
    buildTypes {
        getByName("release") {
            // The key of the shop. The test key signs a release only when the build says that it is a test: a store refuses such a build,
            // and it cannot update an app that is installed already.
            signingConfig = when {
                keystorePropertiesFile.exists() -> signingConfigs.getByName("release")
                isTestSigning -> signingConfigs.getByName("debug")
                else -> null
            }

            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }

}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
