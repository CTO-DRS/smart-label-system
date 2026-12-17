group = "com.ctodrs.sls_ocr_android"
version = "0.1.0"

buildscript {
    val kotlinVersion = "2.4.0"
    repositories {
        google()
        mavenCentral()
    }

    dependencies {
        classpath("com.android.tools.build:gradle:9.1.0")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlinVersion")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
        // Tesseract4Android is published on JitPack only (README:
        // https://github.com/adaptech-cz/Tesseract4Android). Restricted to its group.
        maven {
            url = uri("https://jitpack.io")
            content { includeGroup("cz.adaptech.tesseract4android") }
        }
    }
}

plugins {
    id("com.android.library")
}

android {
    namespace = "com.ctodrs.sls_ocr_android"

    compileSdk = 36

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    sourceSets {
        getByName("main") {
            java.srcDirs("src/main/kotlin")
        }
    }

    defaultConfig {
        minSdk = 26
        consumerProguardFiles("consumer-rules.pro")
    }
}

dependencies {
    // Apache-2.0. Tesseract 5.5.1, Leptonica 1.85.0, libjpeg v9f, libpng 1.6.48.
    // Standard (single-thread) variant; no language data inside.
    implementation("cz.adaptech.tesseract4android:tesseract4android:4.9.0")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}
