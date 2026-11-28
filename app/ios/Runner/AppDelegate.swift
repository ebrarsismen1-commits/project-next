import CoreLocation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  /// Kept alive for the app's lifetime; it owns the CLLocationManager.
  private var location: LocationBridge?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // The phone's IANA timezone for logs and sign-in (lib/core/device_timezone.dart); no plugin needed.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ProjectNextDevice") {
      let channel = FlutterMethodChannel(name: "project_next/device", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler { call, result in
        if call.method == "timezone" {
          result(TimeZone.current.identifier)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }
    // D-076 live GPS recording (lib/core/location_channel.dart): CoreLocation directly, no package.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ProjectNextLocation") {
      location = LocationBridge(messenger: registrar.messenger())
    }
  }
}

/// D-076: location only while a recording is active. When In Use permission (never Always); background
/// updates are switched on at start and off at stop, so iOS shows the location indicator only during a
/// session. Best accuracy, no distance filter, no automatic pausing (the Dart model decides auto-pause).
final class LocationBridge: NSObject, CLLocationManagerDelegate, FlutterStreamHandler {
  private let manager = CLLocationManager()
  private var sink: FlutterEventSink?
  private var pendingPermission: [FlutterResult] = []
  private var recording = false

  init(messenger: FlutterBinaryMessenger) {
    super.init()
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyBest
    manager.distanceFilter = kCLDistanceFilterNone
    manager.pausesLocationUpdatesAutomatically = false
    let methods = FlutterMethodChannel(name: "project_next/location", binaryMessenger: messenger)
    methods.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result)
    }
    FlutterEventChannel(name: "project_next/location/fixes", binaryMessenger: messenger)
      .setStreamHandler(self)
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    switch call.method {
    case "status":
      result(statusName(manager.authorizationStatus))
    case "requestWhenInUse":
      if manager.authorizationStatus == .notDetermined {
        pendingPermission.append(result)
        manager.requestWhenInUseAuthorization()
      } else {
        result(statusName(manager.authorizationStatus))
      }
    case "start":
      let sport = (call.arguments as? [String: Any])?["sport"] as? String ?? "RUN"
      result(start(sport: sport))
    case "stop":
      stop()
      result(nil)
    case "openSettings":
      // Permission denied (Brand §7): the app's own Settings page.
      if let url = URL(string: UIApplication.openSettingsURLString) {
        UIApplication.shared.open(url)
      }
      result(nil)
    case "accuracy":
      // Precise Location switch (Brand §7): "full" or "reduced".
      result(manager.accuracyAuthorization == .fullAccuracy ? "full" : "reduced")
    case "requestPrecise":
      // One-time full accuracy for this recording; purpose key PreciseRoute (InfoPlist).
      manager.requestTemporaryFullAccuracyAuthorization(withPurposeKey: "PreciseRoute") { [weak self] _ in
        result(self?.manager.accuracyAuthorization == .fullAccuracy ? "full" : "reduced")
      }
    case "storageDir":
      // Where the Dart side keeps the in-progress recording (crash-safe, app-private).
      let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
      if let dir {
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
      }
      result(dir?.path)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// Per-sport activity type (D-076). Apple's `.fitness` covers walking, running and cycling; the switch keeps
  /// the mapping explicit so a future sport can pick its own type.
  private func activityType(_ sport: String) -> CLActivityType {
    switch sport {
    case "RUN", "WALK", "HIKE": return .fitness
    case "RIDE": return .fitness
    default: return .fitness
    }
  }

  private func start(sport: String) -> String {
    let status = manager.authorizationStatus
    guard status == .authorizedWhenInUse || status == .authorizedAlways else {
      return statusName(status)
    }
    manager.activityType = activityType(sport)
    manager.allowsBackgroundLocationUpdates = true
    manager.showsBackgroundLocationIndicator = true
    recording = true
    manager.startUpdatingLocation()
    return "recording"
  }

  private func stop() {
    manager.stopUpdatingLocation()
    manager.allowsBackgroundLocationUpdates = false
    recording = false
  }

  private func statusName(_ s: CLAuthorizationStatus) -> String {
    switch s {
    case .notDetermined: return "notDetermined"
    case .restricted: return "restricted"
    case .denied: return "denied"
    case .authorizedAlways: return "always"
    case .authorizedWhenInUse: return "whenInUse"
    @unknown default: return "denied"
    }
  }

  // MARK: CLLocationManagerDelegate

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    guard manager.authorizationStatus != .notDetermined else { return }
    let name = statusName(manager.authorizationStatus)
    pendingPermission.forEach { $0(name) }
    pendingPermission.removeAll()
    // Permission taken away mid-session: stop rather than record silently in a degraded state.
    let allowed = manager.authorizationStatus == .authorizedWhenInUse
      || manager.authorizationStatus == .authorizedAlways
    if recording && !allowed {
      stop()
      sink?(FlutterError(code: "permission_revoked", message: name, details: nil))
    }
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard recording, let sink else { return }
    for l in locations {
      // Challenge GPS_RECORDING.md §2.1 (G-P3): per-point source flags. nil sourceInformation is sent as
      // null (NSNull), never false: an unknown is not a signal.
      let info = l.sourceInformation
      sink([
        "lat": l.coordinate.latitude,
        "lon": l.coordinate.longitude,
        "acc": l.horizontalAccuracy,
        "alt": l.altitude,
        "speed": l.speed,
        "course": l.course,
        "ts": Int64(l.timestamp.timeIntervalSince1970 * 1000),
        "simulated": info.map { $0.isSimulatedBySoftware as Any } ?? NSNull(),
        "accessory": info.map { $0.isProducedByAccessory as Any } ?? NSNull(),
      ])
    }
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    // kCLErrorLocationUnknown is transient (no fix yet); report anything else.
    if (error as? CLError)?.code == .locationUnknown { return }
    sink?(FlutterError(code: "location_error", message: error.localizedDescription, details: nil))
  }

  // MARK: FlutterStreamHandler

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    sink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    return nil
  }
}
