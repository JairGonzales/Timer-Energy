// Archivo: android/build.gradle.kts

buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // 👇 ESTA ES LA LÍNEA CLAVE QUE FALTABA 👇
        classpath("com.google.gms:google-services:4.4.2") 
        // Puedes cambiar 4.4.2 por la versión más reciente si lo deseas
    }
}

// ----------------------------------------------------
// (El resto de tu archivo original va aquí abajo)
// ----------------------------------------------------

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}