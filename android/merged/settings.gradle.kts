// The merged Android project of CYLSearchViewController (docs/android-and-cross-platform.md): the five search projects
// translated in ../, the CYL search API that matches iOS, and one example app with CYLTabBarController's tab bar.
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
        // SVGAPlayer-Android (com.github.yyued) is only on JitPack: the SVGA tab icons (CYLTabBarController issue #415).
        // SVGAPlayer-Android (com.github.yyued) and CYLDeallocBlockExecutor (com.github.ChenYilong, a dependency of cyltabbar) are
        // only on JitPack.
        maven("https://jitpack.io") { content { includeGroup("com.github.yyued"); includeGroup("com.github.ChenYilong"); includeGroup("com.github.ChenYilong.CYLDeallocBlockExecutor") } }
    }
}
rootProject.name = "CYLSearchAndroid"

// CYLTabBarController's, CollectionViewClassifyMenu's and CYLTableViewPlaceHolder's Android libraries are not on Maven, and Gradle cannot pin a git
// dependency to a commit. So the commits in gradle.properties (`cyl.tabbar.commit`, `cyl.classifymenu.commit`: the
// newest commit on any branch of each repository) are checked out into .cyl-deps/ and their library modules are built
// from source. `-Pcyl.tabbar.dir=<checkout>` / `-Pcyl.classifymenu.dir=<checkout>` (or CYL_TABBAR_DIR /
// CYL_CLASSIFYMENU_DIR) use a local checkout instead, for development only.
fun pinnedCheckout(name: String, url: String, commitProperty: String, dirProperty: String, environment: String,
    vararg folders: String): File {
    val commit = providers.gradleProperty(commitProperty).get()
    (providers.gradleProperty(dirProperty).orNull ?: System.getenv(environment))?.let { return File(it) }
    val dir = File(settingsDir, ".cyl-deps/$name")
    // Each step has a time limit and one retry: a checkout of the partial clone downloads its blobs lazily and once hung
    // for 28 minutes on Windows (2026-11-19, OneDrive syncing the folder); long paths are on for deep example folders.
    // Network git uses HTTP/1.1 (docs/instructions/git.md): over HTTP/2 a clone hung with no output for 12 minutes (2026-12-09).
    fun git(vararg args: String) {
        repeat(2) { attempt ->
            val process = ProcessBuilder(listOf("git", "-c", "core.longpaths=true", "-c", "http.version=HTTP/1.1") + args).directory(dir.parentFile).inheritIO().start()
            if (process.waitFor(10, java.util.concurrent.TimeUnit.MINUTES)) {
                check(process.exitValue() == 0) { "git ${args.joinToString(" ")} failed" }
                return
            }
            process.destroyForcibly()
            File(dir, ".git/index.lock").delete()
            check(attempt == 0) { "git ${args.joinToString(" ")} timed out twice" }
        }
    }
    dir.parentFile.mkdirs()
    // Only the pinned commit, shallow (docs/instructions/dependencies.md, "Sub-dependencies come from the `-Swift` mirrors"):
    // no mirror carries the Android modules, and a clone downloads every commit and tree of the history.
    if (!File(dir, ".git").exists()) {
        dir.mkdirs()
        git("-C", dir.name, "init", "-q")
        git("-C", dir.name, "remote", "add", "origin", url)
    }
    // The lazy blob downloads of later checkouts read the repository's own setting.
    git("-C", dir.name, "config", "http.version", "HTTP/1.1")
    val head = ProcessBuilder("git", "rev-parse", "HEAD").directory(dir).start().inputStream.bufferedReader().readText().trim()
    if (head != commit) {
        // Only the folders the build reads (and the root files): a full checkout downloads hundreds of MB of docs
        // and screenshots, which passed the time limit on a slow network (2026-11-30).
        git("-C", dir.name, "sparse-checkout", "set", *folders)
        git("-C", dir.name, "fetch", "--depth", "1", "--filter=blob:none", "origin", commit)
        git("-C", dir.name, "checkout", "--force", "FETCH_HEAD")
    }
    return dir
}

val cylTabBarDir = pinnedCheckout("CYLTabBarController", "https://github.com/ChenYilong/CYLTabBarController.git",
    "cyl.tabbar.commit", "cyl.tabbar.dir", "CYL_TABBAR_DIR",
    "Example-Android", "Example-Shared")
include(":tabpages", ":cylutils", ":cylbadge", ":cylanimateditem", ":cyltabbar")
project(":tabpages").projectDir = File(cylTabBarDir, "Example-Android/tabpages")
// CYLBadge, the one badge component (:cylanimateditem and :cyltabbar depend on it), and its base CYLUtils.
project(":cylutils").projectDir = File(cylTabBarDir, "Example-Android/cylutils")
project(":cylbadge").projectDir = File(cylTabBarDir, "Example-Android/cylbadge")
// The shared animated icon + title component (CYLAnimatedItemView and the animation engine, no animation library):
// :cyltabbar depends on it, and CollectionViewClassifyMenu's CYLTagButton (the search bar items) subclasses it through
// the Maven coordinate io.github.chenyilong:cyl-animated-item, substituted by this project in
// build.gradle.kts. Guide: https://github.com/ChenYilong/CYLTabBarController/blob/feat/cross-platform-components/docs/Animated-Item.md
project(":cylanimateditem").projectDir = File(cylTabBarDir, "Example-Android/cylanimateditem")
project(":cyltabbar").projectDir = File(cylTabBarDir, "Example-Android/cyltabbar")

// CollectionViewClassifyMenu's merged Android library: the tag views of the tag suggestion style (CYLTagListView).
val cylClassifyMenuDir = pinnedCheckout("CollectionViewClassifyMenu", "https://github.com/ChenYilong/CollectionViewClassifyMenu.git",
    "cyl.classifymenu.commit", "cyl.classifymenu.dir", "CYL_CLASSIFYMENU_DIR", "android")
include(":classifymenu")
project(":classifymenu").projectDir = File(cylClassifyMenuDir, "android/merged/library")

// CYLTableViewPlaceHolder's Android placeholder module: the empty search results placeholder (CYLPlaceholderStackView).
val cylPlaceholderDir = pinnedCheckout("CYLTableViewPlaceHolder", "https://github.com/ChenYilong/CYLTableViewPlaceHolder.git",
    "cyl.placeholder.commit", "cyl.placeholder.dir", "CYL_PLACEHOLDER_DIR", "android")
include(":placeholder")
project(":placeholder").projectDir = File(cylPlaceholderDir, "android/placeholder")
// Its animations play through CYLTabBarController's :cylanimateditem engine (included above); since CYLTableViewPlaceHolder
// moved onto CYLAnimatedItem it has no Lottie module of its own: the app adds the Lottie library.
// Its pull-to-refresh (package com.cyl.refresh, depends on :placeholder only): CYLSearchView's refresh API calls it.
include(":placeholder-refresh")
project(":placeholder-refresh").projectDir = File(cylPlaceholderDir, "android/merged/library")

// The five translated projects, as library modules (each keeps its own resources and package).
include(":search-lapism", ":search-materialsearchview", ":search-multisearchview")
// The upstream samples that run as activities.
include(":sample-materialsearchview", ":sample-multisearchview", ":sample-yechaoa", ":sample-reveal")
// The CYL API that matches the iOS library, and the example app.
include(":cylsearch", ":app")
// The optional room of the BottomSearchBar above the tab bar (not published).
include(":cylsearch-bottombar")
