// Read properties from pubspec.yaml
val pubspecFile = file("../pubspec.yaml").readText()
val pubspecName = Regex("^name:\\s*(.+)$", RegexOption.MULTILINE).find(pubspecFile)!!.groupValues[1].trim()
val pubspecVersion = Regex("^version:\\s*(.+)$", RegexOption.MULTILINE).find(pubspecFile)!!.groupValues[1].trim()

group = "com.example.$pubspecName"
version = pubspecVersion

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
    }
}

plugins {
    id("com.android.library")
}

// AGP 9 compiles Kotlin itself ("built-in Kotlin") and rejects the Kotlin
// Gradle Plugin; AGP 8, or an app that opts out with
// `android.builtInKotlin=false`, still needs it applied.
val agpMajor = com.android.Version.ANDROID_GRADLE_PLUGIN_VERSION.substringBefore('.').toInt()
val builtInKotlin =
    agpMajor >= 9 &&
        providers.gradleProperty("android.builtInKotlin").getOrElse("true").toBoolean()
if (!builtInKotlin) {
    pluginManager.apply("kotlin-android")
}

android {
    namespace = "com.example.dbas_filesystem"

    compileSdk = 36

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    sourceSets {
        getByName("main") {
            java.srcDirs("src/main/kotlin")
        }
        getByName("test") {
            java.srcDirs("src/test/kotlin")
        }
    }

    defaultConfig {
        minSdk = 24
    }

    testOptions {
        unitTests {
            isIncludeAndroidResources = true
            all {
                it.useJUnitPlatform()

                it.outputs.upToDateWhen { false }

                it.testLogging {
                    events("passed", "skipped", "failed", "standardOut", "standardError")
                    showStandardStreams = true
                }
            }
        }
    }
}

tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    testImplementation("org.jetbrains.kotlin:kotlin-test-junit5")
    testImplementation("org.mockito:mockito-core:5.25.0")
}
