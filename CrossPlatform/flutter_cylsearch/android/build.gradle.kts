// The Android side of flutter_cylsearch. It depends on the `cylsearch` module of android/merged by its coordinates
// (io.github.chenyilong:cyl-search-view-controller); the app's settings.gradle.kts includes android/merged as a composite build that
// substitutes it (see example/android/settings.gradle.kts), so the core is built from source with its pinned
// sub-repositories. No buildscript: the plugin uses the app's Android Gradle plugin (built-in Kotlin). A pinned AGP
// classpath loads a second AGP next to the app's and fails ("DefaultAndroidSourceSet cannot be cast to
// AndroidLibrarySourceSet" with the Flutter template's AGP 9.1.0); AGP 9.2.1 itself needs Gradle 9.4.1. The example uses
// AGP 9.2.1, as android/merged and React Native 0.88 (one AGP version per composite build).
group = "com.cyl.search.flutter_cylsearch"
version = "0.1.0"

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// CYLDeallocBlockExecutor (group com.github.ChenYilong.CYLDeallocBlockExecutor) is only on JitPack:
// cyl-utils, under cylsearch's ClassifyMenu and PlaceHolder, depends on it. rootProject.allprojects, not
// allprojects: the app project (:app) resolves the runtime classpath, and a plugin's allprojects covers only the plugin.
// The regex matches the subgroup (includeGroup is an exact match). As cyl_tag_list 1.0.5 (CollectionViewClassifyMenu PR 66).
rootProject.allprojects {
    repositories {
        maven("https://jitpack.io") { content { includeGroupByRegex("com\\.github\\.ChenYilong(\\..+)?") } }
    }
}

plugins {
    id("com.android.library")
}

android {
    namespace = "com.cyl.search.flutter_cylsearch"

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

                // The mirror of Central that Robolectric downloads from (as :cylsearch): Central answers 429 to CI runners.
                it.systemProperty("robolectric.dependency.repo.url", "https://maven-central.storage-download.googleapis.com/maven2")

                it.outputs.upToDateWhen { false }

                it.testLogging {
                    events("passed", "skipped", "failed", "standardOut", "standardError")
                    showStandardStreams = true
                }
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

val junitVersion = "4.13.2"
val robolectricVersion = "4.14.1"
val vintageEngineVersion = "5.11.4"

dependencies {
    testImplementation("org.jetbrains.kotlin:kotlin-test")
    testImplementation("org.mockito:mockito-core:5.0.0")
    // Robolectric's tests are JUnit 4; the engine runs them on the JUnit Platform set above.
    testImplementation("junit:junit:$junitVersion")
    testImplementation("org.robolectric:robolectric:$robolectricVersion")
    testRuntimeOnly("org.junit.vintage:junit-vintage-engine:$vintageEngineVersion")
}

dependencies {
    implementation("io.github.chenyilong:cyl-search-view-controller:0.1.3")
    implementation("androidx.appcompat:appcompat:1.7.0")
}
