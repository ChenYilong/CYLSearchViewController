# Regenerates CYLTabBarSPM.xcodeproj (run `ruby generate.rb` in this folder; needs the xcodeproj gem of CocoaPods).
require 'xcodeproj'
# CYLTabBarController-Swift is the source mirror of CYLTabBarController (about 2.7 MB instead of 291 MB); version 1.100.1 (d5c62923) of it, which names CYLDeallocBlockExecutor-Swift.
VERSION = '1.100.1'
proj = Xcodeproj::Project.new('CYLTabBarSPM.xcodeproj')
target = proj.new_target(:application, 'CYLTabBarSPM', :ios, '15.0')
group = proj.main_group.new_group('App', 'App')
target.add_file_references([group.new_file('AppDelegate.swift')])
target.build_configurations.each do |c|
  s = c.build_settings
  s['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.cyl.CYLTabBarSPM'
  s['SWIFT_VERSION'] = '5.0'
  s['GENERATE_INFOPLIST_FILE'] = 'YES'
  s['INFOPLIST_KEY_UILaunchScreen_Generation'] = 'YES'
  s['INFOPLIST_KEY_UIApplicationSceneManifest_Generation'] = 'YES'
  s['INFOPLIST_KEY_CFBundleDisplayName'] = 'CYLTabBarSPM'
  s['TARGETED_DEVICE_FAMILY'] = '1'
  s['CURRENT_PROJECT_VERSION'] = '1'
  s['MARKETING_VERSION'] = '1.0'
  s['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
end
ref = proj.new(Xcodeproj::Project::Object::XCRemoteSwiftPackageReference)
ref.repositoryURL = 'https://github.com/ChenYilong/CYLTabBarController-Swift.git'
ref.requirement = { 'kind' => 'upToNextMajorVersion', 'minimumVersion' => VERSION }
proj.root_object.package_references << ref
%w[CYLTabBarController CYLBadge].each do |name|
  dep = proj.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
  dep.package = ref
  dep.product_name = name
  target.package_product_dependencies << dep
  bf = proj.new(Xcodeproj::Project::Object::PBXBuildFile)
  bf.product_ref = dep
  target.frameworks_build_phase.files << bf
end
proj.save
scheme = Xcodeproj::XCScheme.new
scheme.add_build_target(target)
scheme.set_launch_target(target)
scheme.save_as('CYLTabBarSPM.xcodeproj', 'CYLTabBarSPM', true)
