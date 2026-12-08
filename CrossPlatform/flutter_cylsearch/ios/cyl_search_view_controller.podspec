#
# The Flutter plugin of CYLSearchViewController: the native CYLSearchView and CYLSearchBarView as platform views. In
# this repository the example uses Swift Package Manager (no Podfile; the core comes from the published mirror, see
# Package.swift); this podspec stays for apps that use CocoaPods.
#
Pod::Spec.new do |s|
  s.name             = 'cyl_search_view_controller'
  s.version          = '0.1.0'
  s.summary          = 'CYLSearchViewController (iOS) and its Android version as Flutter widgets'
  s.description      = 'The native search page and search bar of CYLSearchViewController as Flutter platform views.'
  s.homepage         = 'https://github.com/ChenYilong/CYLSearchViewController'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'ChenYilong' => 'luohanchenyilong@163.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'cyl_search_view_controller/Sources/cyl_search_view_controller/**/*.swift'
  # The same privacy manifest as the Swift package ships.
  s.resource_bundles = { 'flutter_cylsearch_privacy' => ['cyl_search_view_controller/Sources/cyl_search_view_controller/PrivacyInfo.xcprivacy'] }
  s.dependency 'Flutter'
  s.dependency 'CYLSearchViewController'
  # The tag list widget wraps CollectionViewClassifyMenu's CYLTagListView directly. The plugin names
  # CYLTableViewPlaceHolder's CYLPlaceholderScenario (the core's emptyResultsScenario), and Swift needs a direct import
  # for that; it is the core's placeholder sub-dependency, not a search library. No other search library is used.
  s.dependency 'CollectionViewClassifyMenu'
  s.dependency 'CYLTableViewPlaceHolder/Core'
  s.platform = :ios, '15.0'
  s.static_framework = true
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
