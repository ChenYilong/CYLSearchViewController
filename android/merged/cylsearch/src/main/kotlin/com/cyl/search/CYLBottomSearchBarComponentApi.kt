package com.cyl.search

/**
 * Marks the BottomSearchBar calls that the optional module `:cylsearch-bottombar` makes for an app: it supplies the room the
 * tab bar needs. An app without that module opts in and passes its own `CYLSearchBottomBarGeometry`.
 */
@RequiresOptIn(message = "Use CYLTabBarBottomSearchBar from the cylsearch-bottombar module, or opt in and pass your own geometry.")
@Retention(AnnotationRetention.BINARY)
@Target(AnnotationTarget.FUNCTION)
annotation class CYLBottomSearchBarComponentApi
