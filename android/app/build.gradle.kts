import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    alias(libs.plugins.android.application)
    alias(libs.plugins.kotlin.android)
}

// Override with: ./gradlew :app:assembleDebug -PskyceerBaseUrl=http://192.168.1.50:3000
// 10.0.2.2 is the emulator's alias for the host loopback. For a physical device
// on the same network, pass the machine's LAN IP. For GPS check-in (secure
// origin) use `adb reverse tcp:3000 tcp:3000` with http://127.0.0.1:3000.
val skyceerBaseUrl = providers.gradleProperty("skyceerBaseUrl")
    .getOrElse("http://10.0.2.2:3000")
    .trimEnd('/')

android {
    namespace = "com.example.skyceerandroid"
    compileSdk = 35

    defaultConfig {
        applicationId = "com.example.skyceerandroid"
        minSdk = 28
        targetSdk = 35
        versionCode = 1
        versionName = "1.0"

        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"

        buildConfigField("String", "BASE_URL", "\"$skyceerBaseUrl\"")
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    buildFeatures {
        buildConfig = true
    }
    packaging {
        resources {
            // OkHttp 5 and jspecify both ship this OSGI manifest.
            excludes += "META-INF/versions/9/OSGI-INF/MANIFEST.MF"
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(JvmTarget.JVM_17)
    }
}

dependencies {
    implementation(libs.hotwire.native.core)
    implementation(libs.hotwire.native.navigation.fragments)
    implementation(libs.androidx.constraintlayout)
    implementation(libs.androidx.material)

    testImplementation(libs.junit)
    androidTestImplementation(libs.androidx.junit)
    androidTestImplementation(libs.androidx.espresso.core)
}
