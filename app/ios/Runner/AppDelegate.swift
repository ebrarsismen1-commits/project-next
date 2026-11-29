import AuthenticationServices
import CoreLocation
import CryptoKit
import Flutter
import PhotosUI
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
    // ADR-0006 / T-3 sign-in (lib/core/auth_providers.dart): system sheets, no SDK. Used only by builds that
    // turn AUTH_APPLE / AUTH_GOOGLE on.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ProjectNextAuth") {
      auth = AuthBridge(messenger: registrar.messenger())
    }
    // D-084 photo meal analysis (lib/core/meal_photo.dart): camera or PHPicker (no photo-library permission),
    // EXIF stripped and downscaled here before the app uploads anything. No package.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ProjectNextMealPhoto") {
      mealPhoto = MealPhotoBridge(messenger: registrar.messenger())
    }
  }

  private var auth: AuthBridge?
  private var mealPhoto: MealPhotoBridge?
}

/// D-084: one meal photo from the camera (UIImagePickerController) or the photo picker (PHPickerViewController,
/// which runs out of process and needs no photo-library permission). The image is redrawn into a new bitmap at
/// most 1024 px on its long side and encoded as JPEG, so no EXIF, GPS or other metadata survives. Returns the
/// JPEG bytes, or nil when the user cancels.
final class MealPhotoBridge: NSObject, PHPickerViewControllerDelegate, UIImagePickerControllerDelegate,
  UINavigationControllerDelegate
{
  static let maxSide: CGFloat = 1024
  static let maxBytes = 5 * 1024 * 1024
  private var pending: FlutterResult?

  init(messenger: FlutterBinaryMessenger) {
    super.init()
    FlutterMethodChannel(name: "project_next/meal_photo", binaryMessenger: messenger)
      .setMethodCallHandler { [weak self] call, result in
        guard call.method == "pick", let self,
          let source = (call.arguments as? [String: Any])?["source"] as? String
        else {
          result(FlutterMethodNotImplemented)
          return
        }
        if self.pending != nil {
          result(FlutterError(code: "busy", message: nil, details: nil))
          return
        }
        self.pick(source, result)
      }
  }

  private func pick(_ source: String, _ result: @escaping FlutterResult) {
    guard let top = Self.topController() else {
      result(FlutterError(code: "no_window", message: nil, details: nil))
      return
    }
    if source == "camera" {
      guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
        result(FlutterError(code: "camera_unavailable", message: nil, details: nil))
        return
      }
      pending = result
      let picker = UIImagePickerController()
      picker.sourceType = .camera
      picker.delegate = self
      top.present(picker, animated: true)
    } else {
      pending = result
      var config = PHPickerConfiguration()  // no PHPhotoLibrary: no library permission prompt
      config.filter = .images
      config.selectionLimit = 1
      let picker = PHPickerViewController(configuration: config)
      picker.delegate = self
      top.present(picker, animated: true)
    }
  }

  func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
    picker.dismiss(animated: true)
    guard let item = results.first?.itemProvider, item.canLoadObject(ofClass: UIImage.self) else {
      finish(nil)
      return
    }
    item.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
      DispatchQueue.main.async { self?.finish(object as? UIImage) }
    }
  }

  func imagePickerController(
    _ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
  ) {
    picker.dismiss(animated: true)
    finish(info[.originalImage] as? UIImage)
  }

  func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
    picker.dismiss(animated: true)
    finish(nil)
  }

  private func finish(_ image: UIImage?) {
    guard let result = pending else { return }
    pending = nil
    guard let image, let data = Self.cleanJpeg(image) else {
      result(nil)
      return
    }
    result(FlutterStandardTypedData(bytes: data))
  }

  /// A fresh bitmap (orientation applied, scale 1) re-encoded as JPEG: no source metadata is carried over.
  static func cleanJpeg(_ image: UIImage) -> Data? {
    let w = image.size.width, h = image.size.height
    guard w > 0, h > 0 else { return nil }
    let k = min(1, maxSide / max(w, h))
    let size = CGSize(width: (w * k).rounded(), height: (h * k).rounded())
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = true
    let drawn = UIGraphicsImageRenderer(size: size, format: format).image { _ in
      image.draw(in: CGRect(origin: .zero, size: size))
    }
    var quality: CGFloat = 0.8
    var data = drawn.jpegData(compressionQuality: quality)
    while let d = data, d.count > maxBytes, quality > 0.3 {
      quality -= 0.15
      data = drawn.jpegData(compressionQuality: quality)
    }
    return data
  }

  private static func topController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let window = scenes.flatMap(\.windows).first { $0.isKeyWindow } ?? scenes.first?.windows.first
    var top = window?.rootViewController
    while let next = top?.presentedViewController { top = next }
    return top
  }
}

/// ADR-0006: Sign in with Apple (AuthenticationServices) and Google (OAuth 2.0 authorization code + PKCE in an
/// ASWebAuthenticationSession, no Google SDK). Returns the provider's ID token; the server verifies it.
/// The raw nonce from our server is hashed here (SHA-256, hex) and given to the provider, so the token's
/// `nonce` claim is that hash.
/// Release setup (Founder, F-1/F-5): the "Sign in with Apple" capability in Runner.entitlements, and an iOS
/// OAuth client ID for Google (GOOGLE_IOS_CLIENT_ID). Neither exists yet, so both buttons stay off.
final class AuthBridge: NSObject, ASAuthorizationControllerDelegate,
  ASAuthorizationControllerPresentationContextProviding, ASWebAuthenticationPresentationContextProviding
{
  private var pending: FlutterResult?
  private var webSession: ASWebAuthenticationSession?

  init(messenger: FlutterBinaryMessenger) {
    super.init()
    FlutterMethodChannel(name: "project_next/auth", binaryMessenger: messenger)
      .setMethodCallHandler { [weak self] call, result in
        guard call.method == "signIn", let self,
          let args = call.arguments as? [String: Any],
          let provider = args["provider"] as? String,
          let nonce = args["nonce"] as? String
        else {
          result(FlutterMethodNotImplemented)
          return
        }
        if self.pending != nil {
          result(FlutterError(code: "busy", message: nil, details: nil))
          return
        }
        self.pending = result
        switch provider {
        case "apple": self.apple(nonce: nonce)
        case "google": self.google(nonce: nonce, clientId: args["clientId"] as? String ?? "")
        default: self.finish(error: "unknown_provider")
        }
      }
  }

  static func sha256Hex(_ s: String) -> String {
    SHA256.hash(data: Data(s.utf8)).map { String(format: "%02x", $0) }.joined()
  }

  private func finish(token: String) {
    pending?(["id_token": token])
    pending = nil
  }

  private func finish(error code: String) {
    pending?(FlutterError(code: code, message: nil, details: nil))
    pending = nil
  }

  // MARK: Apple

  private func apple(nonce: String) {
    let request = ASAuthorizationAppleIDProvider().createRequest()
    request.requestedScopes = []  // identity only; no name or email requested (PRIVACY_BY_DEFAULT)
    request.nonce = Self.sha256Hex(nonce)
    let controller = ASAuthorizationController(authorizationRequests: [request])
    controller.delegate = self
    controller.presentationContextProvider = self
    controller.performRequests()
  }

  func authorizationController(
    controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization
  ) {
    guard let cred = authorization.credential as? ASAuthorizationAppleIDCredential,
      let data = cred.identityToken, let token = String(data: data, encoding: .utf8)
    else { return finish(error: "no_token") }
    finish(token: token)
  }

  func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
    let canceled = (error as? ASAuthorizationError)?.code == .canceled
    finish(error: canceled ? "cancelled" : "failed")
  }

  func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
    keyWindow()
  }

  // MARK: Google (authorization code + PKCE; the iOS client has no secret)

  private func google(nonce: String, clientId: String) {
    let suffix = ".apps.googleusercontent.com"
    guard clientId.hasSuffix(suffix) else { return finish(error: "not_configured") }
    let scheme = "com.googleusercontent.apps." + clientId.dropLast(suffix.count)
    let redirect = "\(scheme):/oauth2redirect"
    let verifier = Self.randomURLSafe(48)
    let challenge = Self.base64url(Data(SHA256.hash(data: Data(verifier.utf8))))
    var c = URLComponents(string: "https://accounts.google.com/o/oauth2/v2/auth")!
    c.queryItems = [
      URLQueryItem(name: "client_id", value: clientId),
      URLQueryItem(name: "redirect_uri", value: redirect),
      URLQueryItem(name: "response_type", value: "code"),
      URLQueryItem(name: "scope", value: "openid"),
      URLQueryItem(name: "code_challenge", value: challenge),
      URLQueryItem(name: "code_challenge_method", value: "S256"),
      URLQueryItem(name: "nonce", value: Self.sha256Hex(nonce)),
    ]
    let session = ASWebAuthenticationSession(url: c.url!, callbackURLScheme: scheme) { [weak self] url, error in
      guard let self else { return }
      if let error = error as? ASWebAuthenticationSessionError, error.code == .canceledLogin {
        return self.finish(error: "cancelled")
      }
      guard let url, let code = URLComponents(url: url, resolvingAgainstBaseURL: false)?
        .queryItems?.first(where: { $0.name == "code" })?.value
      else { return self.finish(error: "failed") }
      self.exchange(code: code, clientId: clientId, redirect: redirect, verifier: verifier)
    }
    session.presentationContextProvider = self
    session.prefersEphemeralWebBrowserSession = true
    webSession = session
    session.start()
  }

  private func exchange(code: String, clientId: String, redirect: String, verifier: String) {
    var req = URLRequest(url: URL(string: "https://oauth2.googleapis.com/token")!)
    req.httpMethod = "POST"
    req.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
    var form = URLComponents()
    form.queryItems = [
      URLQueryItem(name: "code", value: code),
      URLQueryItem(name: "client_id", value: clientId),
      URLQueryItem(name: "redirect_uri", value: redirect),
      URLQueryItem(name: "code_verifier", value: verifier),
      URLQueryItem(name: "grant_type", value: "authorization_code"),
    ]
    req.httpBody = form.percentEncodedQuery?.data(using: .utf8)
    URLSession.shared.dataTask(with: req) { [weak self] data, _, _ in
      let json = data.flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
      DispatchQueue.main.async {
        if let token = json?["id_token"] as? String {
          self?.finish(token: token)
        } else {
          self?.finish(error: "failed")
        }
      }
    }.resume()
  }

  func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
    keyWindow()
  }

  private func keyWindow() -> UIWindow {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    return scenes.flatMap(\.windows).first(where: \.isKeyWindow) ?? UIWindow()
  }

  static func randomURLSafe(_ count: Int) -> String {
    var bytes = [UInt8](repeating: 0, count: count)
    _ = SecRandomCopyBytes(kSecRandomDefault, count, &bytes)
    return base64url(Data(bytes))
  }

  static func base64url(_ d: Data) -> String {
    d.base64EncodedString().replacingOccurrences(of: "+", with: "-")
      .replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: "")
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
