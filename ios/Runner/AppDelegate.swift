import Flutter
import UIKit
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    
    // Read GOOGLE_MAPS_API_KEY from the bundled .env file
    if let envPath = Bundle.main.path(forResource: "flutter_assets/.env", ofType: nil),
       let envContent = try? String(contentsOfFile: envPath) {
      let envLines = envContent.components(separatedBy: .newlines)
      for line in envLines {
        if line.hasPrefix("GOOGLE_MAPS_API_KEY=") {
          var key = line.replacingOccurrences(of: "GOOGLE_MAPS_API_KEY=", with: "")
          key = key.trimmingCharacters(in: .whitespacesAndNewlines)
          key = key.replacingOccurrences(of: "\"", with: "")
          key = key.replacingOccurrences(of: "'", with: "")
          GMSServices.provideAPIKey(key)
          break
        }
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
