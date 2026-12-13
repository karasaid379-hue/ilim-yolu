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
    registerBackupChannel(engineBridge.applicationRegistrar.messenger())
  }

  /// Kullanıcı verisi iCloud ve bilgisayar yedeğine girmez
  /// (bkz. lib/data/device_data.dart).
  private func registerBackupChannel(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "ilim_yolu/yedek", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "haricTut", let paths = call.arguments as? [String] else {
        result(FlutterMethodNotImplemented)
        return
      }
      do {
        for path in paths {
          var url = URL(fileURLWithPath: path)
          var values = URLResourceValues()
          values.isExcludedFromBackup = true
          try url.setResourceValues(values)
        }
        result(nil)
      } catch {
        result(FlutterError(code: "yedek", message: error.localizedDescription, details: nil))
      }
    }
  }
}
