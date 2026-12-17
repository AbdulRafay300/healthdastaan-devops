import Flutter
import UIKit
import UniformTypeIdentifiers

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate, UIDocumentPickerDelegate {
  private var pendingFile: FlutterResult?
  private var privacyView: UIView?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ClinicalFile") else { return }
    let channel = FlutterMethodChannel(
      name: "com.healthdastaan.app/clinical_file", binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "pick", let self else {
        result(FlutterMethodNotImplemented)
        return
      }
      self.pickClinicalFile(result)
    }
  }

  override func applicationWillResignActive(_ application: UIApplication) {
    super.applicationWillResignActive(application)
    showPrivacyOverlay()
  }

  override func applicationDidBecomeActive(_ application: UIApplication) {
    super.applicationDidBecomeActive(application)
    hidePrivacyOverlay()
  }

  private func pickClinicalFile(_ result: @escaping FlutterResult) {
    guard pendingFile == nil,
          let presenter = self.window?.rootViewController else {
      result(FlutterError(code: "BAD_REQUEST", message: nil, details: nil))
      return
    }
    pendingFile = result
    let picker: UIDocumentPickerViewController
    if #available(iOS 14.0, *) {
      picker = UIDocumentPickerViewController(forOpeningContentTypes: [.pdf, .jpeg, .png], asCopy: false)
    } else {
      picker = UIDocumentPickerViewController(documentTypes: ["com.adobe.pdf", "public.jpeg", "public.png"], in: .open)
    }
    picker.delegate = self
    presenter.present(picker, animated: true)
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    let result = pendingFile
    pendingFile = nil
    result?(nil)
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    guard let result = pendingFile else { return }
    pendingFile = nil
    guard let url = urls.first else { result(nil); return }
    DispatchQueue.global(qos: .userInitiated).async {
      let accessed = url.startAccessingSecurityScopedResource()
      defer { if accessed { url.stopAccessingSecurityScopedResource() } }
      var payload: [String: Any]?
      var coordinationError: NSError?
      NSFileCoordinator().coordinate(readingItemAt: url, options: [], error: &coordinationError) { file in
        guard let handle = try? FileHandle(forReadingFrom: file) else { return }
        defer { try? handle.close() }
        let limit = 5 * 1024 * 1024
        guard let bytes = try? handle.read(upToCount: limit + 1), bytes.count <= limit else { return }
        payload = ["name": url.lastPathComponent, "bytes": FlutterStandardTypedData(bytes: bytes)]
      }
      let response = payload
      DispatchQueue.main.async {
        if let response { result(response) }
        else { result(FlutterError(code: "BAD_REQUEST", message: nil, details: nil)) }
      }
    }
  }

  private func showPrivacyOverlay() {
    guard privacyView == nil, let window = self.window else { return }
    let blurEffect = UIBlurEffect(style: .systemThickMaterial)
    let blurView = UIVisualEffectView(effect: blurEffect)
    blurView.frame = window.bounds
    blurView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    window.addSubview(blurView)
    self.privacyView = blurView
  }

  private func hidePrivacyOverlay() {
    privacyView?.removeFromSuperview()
    privacyView = nil
  }
}
