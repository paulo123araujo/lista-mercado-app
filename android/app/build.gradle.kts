import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Chave própria do flavor prod (`make chave`; fora do git). Sem ela, o
// prod sai com a chave de debug: serve para testar, não para publicar.
val dadosDaChave = Properties().apply {
    val arquivo = rootProject.file("key.properties")
    if (arquivo.exists()) arquivo.reader().use { load(it) }
}

android {
    namespace = "com.pauloaraujo.listamercado"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.pauloaraujo.listamercado"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (!dadosDaChave.isEmpty) {
            create("prod") {
                storeFile = file(dadosDaChave.getProperty("storeFile"))
                storePassword = dadosDaChave.getProperty("storePassword")
                keyAlias = dadosDaChave.getProperty("keyAlias")
                keyPassword = dadosDaChave.getProperty("keyPassword")
            }
        }
    }

    buildFeatures {
        resValues = true
    }

    flavorDimensions += "env"
    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            signingConfig = signingConfigs.getByName("debug")
            resValue("string", "app_name", "Lista (dev)")
        }
        create("prod") {
            dimension = "env"
            resValue("string", "app_name", "Lista de Mercado")
            signingConfig = signingConfigs.findByName("prod")
                ?: signingConfigs.getByName("debug")
        }
    }

    buildTypes {
        release {
            // a do buildType venceria a do flavor: fica nula de propósito
            signingConfig = null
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
