# Regenerates CYLSearchSPM.xcodeproj (run `ruby generate.rb` in this folder; needs the xcodeproj gem of CocoaPods).
#
#   CYL_CORE=local   (default) the core is the repository root, "../.." (development)
#   CYL_CORE=remote  the core comes from the repository URL at CYL_CORE_REVISION (acceptance of a cold remote consumer)
#   CYL_DEALLOC_LOCAL=/path/to/CYLDeallocBlockExecutor  a local checkout of that package at the revision the core needs;
#                    a local package at the root of the project overrides the remote one by name. Needed only while
#                    CYLTabBarController's Package.swift names an older revision (docs/Swift-Package-Manager.md, row 1a).
#   CYL_PLACEHOLDER_LOCAL=/path/to/CYLTableViewPlaceHolder  the same for CYLTableViewPlaceHolder (folder named like the package), to test
#                    a PlaceHolder revision that is not pushed yet (row 4e).
#   CYL_TABBAR_LOCAL=/path/to/CYLTabBarController-Swift  the same for the tab bar mirror (folder named CYLTabBarController-Swift, the identity of its URL): it overrides the
#                    tab bar revision that ClassifyMenu or PlaceHolder name, while their pins have not moved (row 4e).
require 'xcodeproj'
CORE = ENV.fetch('CYL_CORE', 'local')
proj = Xcodeproj::Project.new('CYLSearchSPM.xcodeproj')
target = proj.new_target(:application, 'CYLSearchSPM', :ios, '15.0')
group = proj.main_group.new_group('App', 'App')
target.add_file_references([group.new_file('AppDelegate.swift')])
target.build_configurations.each do |c|
  s = c.build_settings
  s['PRODUCT_BUNDLE_IDENTIFIER'] = 'com.cyl.CYLSearchSPM'
  s['SWIFT_VERSION'] = '5.0'
  s['GENERATE_INFOPLIST_FILE'] = 'YES'
  s['INFOPLIST_KEY_UILaunchScreen_Generation'] = 'YES'
  s['INFOPLIST_KEY_UIApplicationSceneManifest_Generation'] = 'YES'
  s['INFOPLIST_KEY_CFBundleDisplayName'] = 'CYLSearchSPM'
  s['TARGETED_DEVICE_FAMILY'] = '1'
  s['CURRENT_PROJECT_VERSION'] = '1'
  s['MARKETING_VERSION'] = '1.0'
  s['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
end

if CORE == 'remote'
  ref = proj.new(Xcodeproj::Project::Object::XCRemoteSwiftPackageReference)
  ref.repositoryURL = 'https://github.com/ChenYilong/CYLSearchViewController.git'
  ref.requirement = { 'kind' => 'revision', 'revision' => ENV.fetch('CYL_CORE_REVISION') }
else
  ref = proj.new(Xcodeproj::Project::Object::XCLocalSwiftPackageReference)
  ref.relative_path = '../..'
end
proj.root_object.package_references << ref
['CYL_DEALLOC_LOCAL', 'CYL_TABBAR_LOCAL', 'CYL_PLACEHOLDER_LOCAL'].each do |name|
  next if (path = ENV[name]).to_s.empty?
  local = proj.new(Xcodeproj::Project::Object::XCLocalSwiftPackageReference)
  local.relative_path = path
  proj.root_object.package_references << local
end

dep = proj.new(Xcodeproj::Project::Object::XCSwiftPackageProductDependency)
dep.package = ref
dep.product_name = 'CYLSearchViewController'
target.package_product_dependencies << dep
bf = proj.new(Xcodeproj::Project::Object::PBXBuildFile)
bf.product_ref = dep
target.frameworks_build_phase.files << bf
proj.save
scheme = Xcodeproj::XCScheme.new
scheme.add_build_target(target)
scheme.set_launch_target(target)
scheme.save_as('CYLSearchSPM.xcodeproj', 'CYLSearchSPM', true)
