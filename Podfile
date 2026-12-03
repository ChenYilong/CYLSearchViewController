platform :ios, '15.0'

ENV['SWIFT_VERSION'] = '5'

project 'CYLSearchExample.xcodeproj'
workspace 'CYLSearchExample.xcworkspace'

target 'CYLSearchExample' do
  # Static frameworks: CollectionViewClassifyMenu is a static framework (its podspec), and a dynamic framework (this
  # pod) cannot depend on a static one.
  use_frameworks! :linkage => :static
  pod 'CYLSearchViewController', :path => '.'
  # Sub-repository (AGENTS.md, "Sub-repositories"): the empty search results placeholder of CYLSearchView and the
  # example's empty states. Pinned to a commit: the one documented exception of the "no commit references" order (2026-12-03), because its tag 1.1.0 has no Core and Lottie subspecs (2.0.0 will); never a local path in a commit.
  pod 'CYLTableViewPlaceHolder', :subspecs => ['Core', 'Lottie'], :git => 'https://github.com/ChenYilong/CYLTableViewPlaceHolder.git', :commit => '97b6093b59ca12749696f5cdc84a003628ecf4e0'
  # Sub-repository (AGENTS.md, "Sub-repositories"): the tag suggestion style of CYLSearchView. Pinned to its newest
  # commit on any branch (`git log --remotes -1`); never a local path in a commit.
  pod 'CollectionViewClassifyMenu', :git => 'https://github.com/ChenYilong/CollectionViewClassifyMenu.git', :tag => '1.0.0'
  # SVGA: the tab icon animations (docs/CYLTabBarController-Integration.md, SVGA TODO).
  pod 'CYLTabBarController', :subspecs => ['Core', 'SVGA', 'CYLFlatDesignTabBar'], :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :tag => '1.100.0'
  # CYLAnimatedItem, the shared animated icon + title component the search bar items subclass: its own pod in
  # CYLTabBarController's repository, not on the trunk yet. The core depends on its Core only; the example adds the
  # engines it plays (docs/animated-icon-component.md).
  pod 'CYLAnimatedItem', :subspecs => ['Core', 'SVGA', 'LottieSwift'], :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :tag => '1.100.0'
  # CYLBadge is the only badge implementation (docs/task-log.md, 2026-11-29); CYLUtils (module CYLUtilsKit) is its base.
  # Both are pods in CYLTabBarController's repository, named by the same tag (1.100.0; they are not on the trunk yet).
  pod 'CYLBadge', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :tag => '1.100.0'
  pod 'CYLUtils', :git => 'https://github.com/ChenYilong/CYLTabBarController.git', :tag => '1.100.0'
  # CYLTabBarController's badge needs CYLDeallocBlockExecutor 1.4 (1.4.0, on the trunk: a plain pod, newest release) (as CollectionViewClassifyMenu's Podfile).
  pod 'CYLDeallocBlockExecutor'

  target 'CYLSearchExampleTests' do
    inherit! :search_paths
  end
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings["IPHONEOS_DEPLOYMENT_TARGET"] = "15.0"
    end
  end
end
