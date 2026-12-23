import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  /// "Şeffaflığı azalt" değişim bildirimi dinleyicisi (kanalla birlikte yaşar).
  private var reduceTransparencyObserver: NSObjectProtocol?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    registerBackupChannel(engineBridge.applicationRegistrar.messenger())
    registerAccessibilityChannel(engineBridge.applicationRegistrar.messenger())
  }

  /// iOS "şeffaflığı azalt" ayarı Dart'a taşınır (bkz.
  /// lib/accessibility_channel.dart). Dart `reduceTransparency` ile ilk değeri
  /// sorar; ayar değişince `reduceTransparencyChanged` bildirimi gelir. Veri
  /// cihazdan çıkmaz; ağ yoktur.
  private func registerAccessibilityChannel(_ messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "ilim/accessibility", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "reduceTransparency" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(UIAccessibility.isReduceTransparencyEnabled)
    }
    if let observer = reduceTransparencyObserver {
      NotificationCenter.default.removeObserver(observer)
    }
    reduceTransparencyObserver = NotificationCenter.default.addObserver(
      forName: UIAccessibility.reduceTransparencyStatusDidChangeNotification,
      object: nil,
      queue: .main
    ) { _ in
      channel.invokeMethod(
        "reduceTransparencyChanged",
        arguments: UIAccessibility.isReduceTransparencyEnabled
      )
    }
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
