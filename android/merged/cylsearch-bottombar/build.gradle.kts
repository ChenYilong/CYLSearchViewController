// The BottomSearchBar's default room above a CYLTabBarController (docs/bottom-search-bar.md, "Room for the tab bar"; iOS
// `CYLBottomSearchBar`). Optional: the core does not depend on the tab bar, and only apps that show the bottom bar add this
// module. Not published: its Maven name is the owner's decision.
plugins {
    alias(libs.plugins.android.library)
    alias(libs.plugins.kotlin.android)
}

android {
    namespace = "com.cyl.search.bottombar"
    compileSdk = 35

    defaultConfig {
        minSdk = 23
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    testOptions {
        // The real controller reads the tab bar's resources.
        unitTests.isIncludeAndroidResources = true
    }

    kotlinOptions {
        jvmTarget = "17"
    }
}

dependencies {
    api(project(":cylsearch"))
    api(project(":cyltabbar"))
    testImplementation(libs.junit)
    testImplementation(libs.robolectric)
    testImplementation(libs.androidx.test.core)
    testImplementation(libs.androidx.appcompat)
    testImplementation(libs.androidx.fragment.ktx)
}

// The mirror of Central that Robolectric downloads from (as :cylsearch).
tasks.withType<Test>().configureEach {
    systemProperty("robolectric.dependency.repo.url", "https://maven-central.storage-download.googleapis.com/maven2")
}
