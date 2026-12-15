// The CYL search API that matches the iOS library (docs/android-api-alignment.md, docs/search-core-merge.md).
plugins {
    alias(libs.plugins.android.library)
    alias(libs.plugins.kotlin.android)
    `maven-publish`
    signing
}

// Maven Central (docs/Publishing-Platforms.md, Android; scripts/publish-android.sh): group io.github.chenyilong (the
// namespace verified for the GitHub account), version from -PcylVersion (the release tag) or the podspec.
// -PcylPublish=true swaps the three sibling modules for their Maven Central coordinates (gradle.properties,
// cyl.*.maven), so the POM and the Gradle module metadata name artifacts a user can download. Without it (development
// and CI) they stay the source modules of the pinned checkouts (settings.gradle.kts).
val podspecVersion: String = Regex("""s\.version\s*=\s*["']([^"']+)["']""")
    .find(rootProject.file("../../CYLSearchViewController.podspec").readText())?.groupValues?.get(1) ?: "0.0.0-SNAPSHOT"
val cylPublish: Boolean = providers.gradleProperty("cylPublish").orNull == "true"
group = "io.github.chenyilong"
version = providers.gradleProperty("cylVersion").orNull ?: podspecVersion
fun sibling(path: String, artifact: String, versionProperty: String): Any =
    if (cylPublish) "io.github.chenyilong:$artifact:${providers.gradleProperty(versionProperty).get()}" else project(path)

android {
    // Published as a Maven artifact (docs/licenses.md): the release AAR with its sources.
    publishing {
        singleVariant("release") {
            withSourcesJar()
        }
    }
    namespace = "com.cyl.search"
    compileSdk = 35

    defaultConfig {
        minSdk = 23
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    testOptions {
        unitTests.isIncludeAndroidResources = true
    }

    sourceSets {
        getByName("main") {
            java.srcDirs("src/main/kotlin")
            res.srcDirs("src/main/res")
        }
        getByName("test") {
            java.srcDirs("src/test/kotlin")
        }
    }
}

dependencies {
    // CYLSearch is the only search kernel: it depends on no other search library (the sample modules that show the
    // upstream libraries keep their own dependencies).
    // The tag suggestion style (CYLSearchSuggestionStyle.Tags) uses CollectionViewClassifyMenu's CYLTagListView.
    api(sibling(":classifymenu", "classifymenu", "cyl.classifymenu.maven"))
    // The empty search results placeholder (CYLSearchView.emptyResultsScenario) is CYLTableViewPlaceHolder's.
    api(sibling(":placeholder", "cyltableviewplaceholder", "cyl.placeholder.maven"))
    // No animation engine in the core (docs/animated-icon-component.md): the placeholders' Lottie animator
    // (through :cylanimateditem) and the animation libraries are added by the app; the still images show otherwise.
    implementation(libs.androidx.appcompat)
    api(libs.androidx.fragment.ktx)
    api(libs.androidx.recyclerview)
    // The pull-to-refresh of CYLSearchView (refreshHandler, setRefreshHandler) is CYLTableViewPlaceHolder's CYLRefresh
    // (CYLRefreshLayout, CYLRefreshNormalHeader, cyl_header): its android/merged/library module, included by
    // settings.gradle.kts as `:placeholder-refresh` from the same pinned checkout as `:placeholder`.
    api(sibling(":placeholder-refresh", "cyltableviewplaceholder-refresh", "cyl.placeholder.maven"))
    implementation(libs.androidx.core.ktx)
    testImplementation(libs.junit)
    testImplementation(libs.robolectric)
    testImplementation(libs.androidx.test.core)
}

// Central needs a javadoc jar; Kotlin sources have no Javadoc, so it carries the API documentation (as CYLTabBarController's).
val javadocJar by tasks.registering(Jar::class) {
    archiveClassifier.set("javadoc")
    from(rootProject.file("../../docs")) {
        include("android-api-alignment.md")
    }
}

afterEvaluate {
    publishing {
        publications {
            create<MavenPublication>("release") {
                from(components["release"])
                groupId = project.group.toString()
                artifactId = "cyl-search-view-controller"
                version = project.version.toString()
                artifact(javadocJar)
                // The AAR carries META-INF/cylsearch/LICENSE (MIT) and the notices of the icons it ships
                // (LICENSE.material-design-icons, Apache-2.0); AGENTS.md, "Licenses in published packages".
                pom {
                    name.set("CYLSearchViewController for Android")
                    description.set("The CYL search core for Android: CYLSearchBarView, CYLSearchView and CYLSearchResources, with the iOS API.")
                    url.set("https://github.com/ChenYilong/CYLSearchViewController")
                    licenses {
                        license {
                            name.set("MIT License")
                            url.set("https://opensource.org/licenses/MIT")
                        }
                        license {
                            name.set("The Apache License, Version 2.0")
                            url.set("https://www.apache.org/licenses/LICENSE-2.0.txt")
                            comments.set("The Material Design icons in the resources (META-INF/cylsearch/LICENSE.material-design-icons)")
                        }
                    }
                    developers {
                        developer {
                            id.set("ChenYilong")
                            name.set("ChenYilong")
                            url.set("https://github.com/ChenYilong")
                        }
                    }
                    scm {
                        url.set("https://github.com/ChenYilong/CYLSearchViewController")
                        connection.set("scm:git:https://github.com/ChenYilong/CYLSearchViewController.git")
                        developerConnection.set("scm:git:ssh://git@github.com/ChenYilong/CYLSearchViewController.git")
                    }
                }
            }
        }
        repositories {
            // `publishReleasePublicationToBuildRepository` checks the artifact locally (build/repo).
            maven {
                name = "build"
                url = uri(layout.buildDirectory.dir("repo"))
            }
            // scripts/publish-android.sh zips this folder into the Central Portal bundle.
            maven {
                name = "staging"
                url = uri(rootProject.layout.buildDirectory.dir("staging-deploy"))
            }
        }
    }
    // Signed only when a key is given (SIGNING_KEY and SIGNING_PASSWORD, the repository secrets), as CYLTabBarController.
    val signingKey = System.getenv("SIGNING_KEY")
    if (!signingKey.isNullOrBlank()) {
        signing {
            useInMemoryPgpKeys(signingKey, System.getenv("SIGNING_PASSWORD") ?: "")
            sign(publishing.publications)
        }
    }
}

// Robolectric downloads its android-all jar at run time; Maven Central answers 429 (rate limit) to the CI runners, which
// failed every Robolectric test. Google's public mirror of Central serves the same files.
tasks.withType<Test>().configureEach {
    systemProperty("robolectric.dependency.repo.url", "https://maven-central.storage-download.googleapis.com/maven2")
}
