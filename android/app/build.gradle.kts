import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // 🚨 NAYA: Firebase Google Services yahan add karein
    id("com.google.gms.google-services")
    id("dev.flutter.flutter-gradle-plugin")
}

// 🔥 NAYA: Aapke Digital Lock (key.properties) ko read karne ka logic
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.bookmybarber.partner"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // 👇🔥 NAYA: Desugaring ko ON karne ka VIP code (Kotlin style)
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // 🚨 Dhyan rahe: Ye ID wahi hona chahiye jo Firebase Console mein dala hai
        applicationId = "com.bookmybarber.partner"
        
        // 🚨 NAYA: Minimum SDK ko 21 ya 23 kar dein taaki Firebase sahi chale
        minSdk = flutter.minSdkVersion 
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // 🚨 NAYA: Agar app badi ho jaye toh ye zaroori hai
        multiDexEnabled = true
    }

    // 🔥 NAYA: Play Store ke lock ko app se jodne ka code
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            keyPassword = keystoreProperties["keyPassword"] as String?
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String?
        }
    }

    buildTypes {
        release {
            // 🔥 YAHAN '.debug' KO HATA KAR '.release' KIYA HAI
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

flutter {
    source = "../.."
}

// 👇🔥 NAYA: Desugaring Library yahan add karni hai
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}