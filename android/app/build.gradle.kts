// Copyright (C) 2026 Gianmarco Florio
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of Katáloga.
//
// Katáloga is free software: you can redistribute it and/or modify it under
// the terms of the GNU General Public License as published by the Free Software
// Foundation, either version 3 of the License, or (at your option) any later
// version.
//
// Katáloga is distributed in the hope that it will be useful, but WITHOUT ANY
// WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR
// A PARTICULAR PURPOSE. See the GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License along with
// Katáloga. If not, see <https://www.gnu.org/licenses/>.

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "io.github.giaflogit.kataloga"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "io.github.giaflogit.kataloga"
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

    // Chiave di firma delle versioni pubblicate. Va usata sempre la stessa:
    // con una chiave diversa Android rifiuta l'aggiornamento. La passa la
    // GitHub Action dai segreti del repository (vedi .github/workflows/release.yml);
    // senza, si costruisce la versione di prova, con la sua chiave.
    val keystoreFile = System.getenv("KATALOGA_KEYSTORE")?.let { file(it) }
    signingConfigs {
        // Chiave delle versioni di prova: è pubblica di proposito (non protegge
        // nulla), serve solo perché ogni versione di prova si installi sopra
        // la precedente senza perdere i dati.
        create("prova") {
            storeFile = file("prova.jks")
            storePassword = "kataloga-prova"
            keyAlias = "prova"
            keyPassword = "kataloga-prova"
        }
        if (keystoreFile != null && keystoreFile.exists()) {
            create("release") {
                storeFile = keystoreFile
                storePassword = System.getenv("KATALOGA_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("KATALOGA_KEY_ALIAS")
                keyPassword = System.getenv("KATALOGA_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            val official = signingConfigs.findByName("release")
            if (official != null) {
                signingConfig = official
                manifestPlaceholders["appName"] = "Katáloga"
            } else {
                // Versione di prova: nome e identificativo diversi, così si può
                // installare accanto alla versione ufficiale senza conflitti.
                signingConfig = signingConfigs.getByName("prova")
                applicationIdSuffix = ".prova"
                manifestPlaceholders["appName"] = "Katáloga (prova)"
            }
        }
        debug {
            signingConfig = signingConfigs.getByName("prova")
            applicationIdSuffix = ".prova"
            manifestPlaceholders["appName"] = "Katáloga (prova)"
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
