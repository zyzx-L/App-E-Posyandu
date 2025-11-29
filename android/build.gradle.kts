// build.gradle.kts (Project level)

plugins {
    id("com.android.application") version "8.7.2" apply false
    id("com.android.library") version "8.7.2" apply false
    id("org.jetbrains.kotlin.android") version "1.9.25" apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Task clean yang benar untuk Kotlin DSL
tasks.register<Delete>("clean") {
    delete(rootProject.buildDir)
}