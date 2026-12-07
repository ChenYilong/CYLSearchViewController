plugins {
    alias(libs.plugins.android.application) apply false
    alias(libs.plugins.android.library) apply false
    alias(libs.plugins.kotlin.android) apply false
    alias(libs.plugins.kotlin.jvm) apply false
    alias(libs.plugins.kotlin.kapt) apply false
}

// CollectionViewClassifyMenu's library (:classifymenu) depends on the Maven coordinate of CYLTabBarController's
// animated icon + title component; this build compiles it from the pinned checkout (:cylanimateditem, settings.gradle.kts).
// Not with -PcylPublish=true (scripts/publish-android.sh): the published POM names Maven Central versions, so the build
// resolves them from Maven Central too, as a user's build does.
val cylPublish = providers.gradleProperty("cylPublish").orNull == "true"
subprojects {
    if (cylPublish) return@subprojects
    configurations.configureEach {
        resolutionStrategy.dependencySubstitution {
            substitute(module("io.github.chenyilong:cyltabbarcontroller-animateditem")).using(project(":cylanimateditem"))
            // CYLTableViewPlaceHolder's :placeholder draws its badge with CYLTabBarController's CYLBadge, by this coordinate.
            substitute(module("io.github.chenyilong:cyltabbarcontroller-badge")).using(project(":cylbadge"))
        }
    }
}
