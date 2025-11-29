// build.gradle.kts (Project level) — versi FINAL yang harus kamu pakai mulai sekarang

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

// Clean task tetap ada, tapi pakai cara yang benar
tasks.register<Delete>("clean") {
    delete(rootProject.buildDir)
}