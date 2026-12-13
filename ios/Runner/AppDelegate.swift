import Flutter
import UIKit
import workmanager_apple

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    // Must match BGTaskSchedulerPermittedIdentifiers and the Dart task names.
    for id in ["heartbeat_check", "watchdog_repair", "auto_mark_check"] {
      WorkmanagerPlugin.registerPeriodicTask(
        withIdentifier: id, frequency: NSNumber(value: 6 * 60 * 60))
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
