import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // Keeps the example's style switch (lib/demo_appearance.dart), as the Android `MainActivity` does.
    FlutterMethodChannel(name: "cyl_demo/appearance", binaryMessenger: engineBridge.applicationRegistrar.messenger())
      .setMethodCallHandler { call, result in
        switch call.method {
        case "get":
          result(UserDefaults.standard.bool(forKey: call.arguments as? String ?? ""))
        case "set":
          let arguments = call.arguments as? [String: Any]
          if let key = arguments?["key"] as? String {
            UserDefaults.standard.set(arguments?["value"] as? Bool == true, forKey: key)
          }
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
  }
}
