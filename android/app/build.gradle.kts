import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKeystore = keystorePropertiesFile.exists()
if (hasReleaseKeystore) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

android {
    namespace = "com.rawat.rawat"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.rawat.rawat"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            manifestPlaceholders["appName"] = "RawatRutin Dev"
        }
        create("staging") {
            dimension = "env"
            applicationIdSuffix = ".staging"
            versionNameSuffix = "-staging"
            manifestPlaceholders["appName"] = "RawatRutin Staging"
        }
        create("prod") {
            dimension = "env"
            manifestPlaceholders["appName"] = "RawatRutin"
        }
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = rootProject.file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // Memakai keystore produksi dari android/key.properties bila tersedia;
            // fallback ke debug key hanya untuk uji coba internal lokal.
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

base {
    archivesName.set("rawatrutin-${flutter.versionName}")
}

androidComponents {
    onVariants { variant ->
        val appVersion = flutter.versionName
        val flavor = variant.flavorName.orEmpty().lowercase()
        val buildTypeName = variant.buildType.orEmpty().lowercase()
        val variantTag = if (flavor.isNotEmpty()) "$flavor-$buildTypeName" else buildTypeName
        val copyTaskName = "copyFlutterApks${variant.name.replaceFirstChar { it.uppercase() }}"
        val flutterApkDirProvider = layout.buildDirectory.dir("outputs/flutter-apk")

        tasks.matching { it.name == copyTaskName }.configureEach {
            doLast {
                val flutterApkDir = flutterApkDirProvider.get().asFile
                val suffixPrefix = if (flavor.isNotEmpty()) "-$flavor-$buildTypeName" else "-$buildTypeName"
                outputs.files.forEach { srcApk ->
                    if (srcApk.exists() && srcApk.extension == "apk") {
                        val middle = srcApk.nameWithoutExtension
                            .removePrefix("app")
                            .removeSuffix(suffixPrefix)
                            .trimStart('-')
                        val targetName = if (middle.isNotEmpty()) {
                            "rawatrutin-$appVersion-$variantTag-$middle.apk"
                        } else {
                            "rawatrutin-$appVersion-$variantTag.apk"
                        }
                        srcApk.copyTo(flutterApkDir.resolve(targetName), overwrite = true)
                    }
                }
            }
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.json:json:20231013")
}

