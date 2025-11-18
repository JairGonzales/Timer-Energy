plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.nuevotimerenergy"
    
    // SDK 35: Corregido de la advertencia anterior.
    compileSdk = 35 
    
    // NDK FIJADO: Corregido de la advertencia anterior.
    ndkVersion = "27.0.12077973" 

    compileOptions {
        // CORRECCIÓN DESUGARING (1/2): Cambiamos a Java 1.8.
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
        
        // CORRECCIÓN DESUGARING (2/2): Habilitamos el desugaring.
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        // Aseguramos que Kotlin también use la versión de Java 1.8.
        jvmTarget = "1.8"
    }

    defaultConfig {
        applicationId = "com.example.nuevotimerenergy"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

// **BLOQUE CRÍTICO FALTANTE**
// CORRECCIÓN DESUGARING (3/3): Añadimos la dependencia de desugaring.
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5") 
}