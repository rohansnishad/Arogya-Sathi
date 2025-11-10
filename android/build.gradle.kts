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

// android/build.gradle.kts

// android/build.gradle.kts

// android/build.gradle.kts

plugins {
    // Use the version your system requires
    id("com.android.application") version "8.7.0" apply false

    // Use the Kotlin version your system required in the previous error
    id("org.jetbrains.kotlin.android") version "1.8.22" apply false

    // Do NOT add the flutter gradle plugin here.
}

tasks.register("clean", Delete::class) {
    delete(rootProject.buildDir)
}