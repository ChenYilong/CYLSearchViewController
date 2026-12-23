Pod::Spec.new do |s|
  s.name = 'CYLSearchViewController'
  s.version = '1.101.2'
  s.summary = 'A configurable search bar and search view for iOS.'
  s.description = 'CYLSearchBar: a UIKit search bar (one field or several searches), a search page with suggestions, results from an injectable data source and pull-to-refresh, and its resources.'
  s.homepage = 'https://github.com/ChenYilong/CYLSearchViewController'
  s.license = { :type => 'MIT', :file => 'LICENSE' }
  s.author = { 'ChenYilong' => 'luohanchenyilong@163.com' }
  s.source = { :git => 'https://github.com/ChenYilong/CYLSearchViewController.git', :tag => s.version.to_s }
  s.platform = :ios, '15.0'
  s.requires_arc = true
  s.frameworks = 'UIKit'
  # The suggestion cache's database store (CYLSearchSuggestionCachePolicyDatabase) uses the system SQLite.
  s.libraries = 'sqlite3'
  s.swift_version = '5.0'
  # A plain `pod 'CYLSearchViewController'` is the core alone, with no tab bar.
  s.default_subspec = 'Core'

  s.subspec 'Core' do |core|
    core.source_files = 'Sources/CYLSearchBar/**/*.swift'
    core.resources = 'Resources/CYLSearchViewController.bundle'
    # The tag suggestion style (CYLSearchSuggestionStyle.tags) shows suggestions in CollectionViewClassifyMenu's
    # CYLTagListView. No version is named: the newest published release is used (owner, 2026-12-03). Until the pod is on the trunk,
    # apps name its :git and :tag in their Podfile (AGENTS.md, "Sub-repositories").
    core.dependency 'CollectionViewClassifyMenu'
    # The search bar items subclass CollectionViewClassifyMenu's CYLTagButton, a CYLAnimatedItemView from the pod and module
    # CYLAnimatedItem (in CYLTabBarController's repository, with no dependency on CYLTabBarController; guide:
    # https://github.com/ChenYilong/CYLTabBarController/blob/feat/cross-platform-components/docs/Animated-Item.md). Its
    # Core shows static images and plays nothing; an app that plays animated icons adds the engine subspecs
    # (CYLAnimatedItem/LottieSwift, .../PAG, .../Rive, .../SVGA, .../GIF). No version is named (newest published release); until the pod
    # is on the trunk, Podfiles name it by :git and :tag.
    # Engine, with no animation library: the search icon asks its animator registry which engines the app added.
    core.dependency 'CYLAnimatedItem/Engine'
    # Every badge of the search bar is CYLBadge's (a pod in CYLTabBarController's repository; no version is named, newest published
    # release; until it is on the trunk, Podfiles name it, and its base CYLUtils, by :git and :tag).
    core.dependency 'CYLBadge'
    # The empty search results placeholder (CYLSearchView.emptyResultsScenario) is CYLTableViewPlaceHolder's
    # CYLPlaceholderStackView, and the refresh API of CYLSearchView (refreshHandler, +setRefreshHandler:forScrollView:)
    # wraps its pull-to-refresh (CYLRefreshNormalHeader). No version is named (newest published release). No other search library:
    # CYLSearchBar is the only search kernel.
    # CYLTableViewPlaceHolder's placeholders prefer an animated icon (their bundled Lottie files) over the still image
    # (docs/core-todo.md). The core depends on no animation engine (docs/animated-icon-component.md): the placeholder's
    # core only, and the app adds the engine (the example adds CYLTableViewPlaceHolder/Lottie); the still image shows
    # otherwise.
    core.dependency 'CYLTableViewPlaceHolder/Core'
    # CYLSearchBarView.focusesOnAppear (focus the field every time the bar appears on screen) takes its moments from
    # CYLDeallocBlockExecutor's life cycle events (didEnterScreen of a UIView, and the app becoming active while on screen). The pod
    # is on the trunk (1.4.0). No version is named: the newest published release is used.
    core.dependency 'CYLDeallocBlockExecutor'
  end

  # The BottomSearchBar style (docs/bottom-search-bar.md): it needs CYLTabBarController for its default height and gaps.
  s.subspec 'BottomBar' do |bar|
    bar.source_files = 'Sources/CYLBottomSearchBar/**/*.swift'
    bar.dependency 'CYLSearchViewController/Core'
    bar.dependency 'CYLTabBarController/Core'
  end
end
