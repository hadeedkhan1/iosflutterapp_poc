import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    
    guard let controller = window?.rootViewController as? FlutterViewController else {
  return super.application(application, didFinishLaunchingWithOptions: launchOptions)
}
    
    let defaultsChannel = FlutterMethodChannel(
      name: "timetracker/userdefaults",
      binaryMessenger: controller.binaryMessenger
    )
defaultsChannel.setMethodCallHandler { call, result in

  guard let defaults = UserDefaults(suiteName: "group.time_tracker_home") else {
    result(FlutterError(
      code: "NO_APP_GROUP",
      message: "Missing app group",
      details: nil
    ))
    return
  }

  if call.method == "getState" {
    let isRunning = defaults.bool(forKey: "global_isRunning")
    let startTime = defaults.double(forKey: "global_startTime")

    result([
      "isRunning": isRunning,
      "startTime": startTime
    ])
  }
}
    
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    if url.scheme == "timetracker" {
      guard let controller = window?.rootViewController as? FlutterViewController else {
  return super.application(app, open: url, options: options)
}

let channel = FlutterMethodChannel(
  name: "timetracker/actions",
  binaryMessenger: controller.binaryMessenger
)

      channel.invokeMethod(url.host ?? "", arguments: nil)
    }
    return super.application(app, open: url, options: options)
  }
}


//   func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
//     GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
//   }
// }
