import Flutter
import UIKit
import AVKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var routePickerView: AVRoutePickerView?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let messenger = engineBridge.applicationRegistrar.messenger()
    setupAirPlayChannel(messenger: messenger)
    setupAudioSessionAndPipChannels(messenger: messenger)
  }

  private func setupAirPlayChannel(messenger: FlutterBinaryMessenger) {
    let airPlayChannel = FlutterMethodChannel(
      name: "com.felixvr.streampulse/airplay",
      binaryMessenger: messenger
    )
    airPlayChannel.setMethodCallHandler({ [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
      if call.method == "showAirPlayPicker" {
        self?.presentAirPlayPicker()
        result(true)
      } else {
        result(FlutterMethodNotImplemented)
      }
    })
  }

  private func topViewController() -> UIViewController? {
    guard let windowScene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
          let root = windowScene.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
      return UIApplication.shared.windows.first(where: { $0.isKeyWindow })?.rootViewController
    }
    var top = root
    while let presented = top.presentedViewController {
      top = presented
    }
    return top
  }

  private func presentAirPlayPicker() {
    DispatchQueue.main.async { [weak self] in
      guard let self = self, let topVC = self.topViewController() else { return }

      if self.routePickerView == nil {
        let picker = AVRoutePickerView(frame: CGRect(x: 0, y: 0, width: 44, height: 44))
        picker.isHidden = true
        topVC.view.addSubview(picker)
        self.routePickerView = picker
      }

      // Simulate a tap on AVRoutePickerView's internal route picker button
      if let picker = self.routePickerView {
        for subview in picker.subviews {
          if let button = subview as? UIButton {
            button.sendActions(for: .touchUpInside)
            return
          }
        }
      }
    }
  }

  private func setupAudioSessionAndPipChannels(messenger: FlutterBinaryMessenger) {
    let audioChannel = FlutterMethodChannel(
      name: "com.felixvr.streampulse/audio_session",
      binaryMessenger: messenger
    )

    do {
      try AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback, options: [.allowAirPlay])
      try AVAudioSession.sharedInstance().setActive(true)
    } catch {
      print("AVAudioSession error: \(error)")
    }

    NotificationCenter.default.addObserver(
      forName: AVAudioSession.interruptionNotification,
      object: nil,
      queue: .main
    ) { notification in
      guard let userInfo = notification.userInfo,
            let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
            let type = AVAudioSession.InterruptionType(rawValue: typeValue) else { return }

      if type == .began {
        audioChannel.invokeMethod("onInterruptionBegan", arguments: nil)
      } else if type == .ended {
        var shouldResume = false
        if let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt {
          let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
          shouldResume = options.contains(.shouldResume)
        }
        audioChannel.invokeMethod("onInterruptionEnded", arguments: ["shouldResume": shouldResume])
      }
    }

    NotificationCenter.default.addObserver(
      forName: AVAudioSession.routeChangeNotification,
      object: nil,
      queue: .main
    ) { notification in
      guard let userInfo = notification.userInfo,
            let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
            let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else { return }

      if reason == .oldDeviceUnavailable {
        audioChannel.invokeMethod("onRouteChanged", arguments: ["reason": "oldDeviceUnavailable"])
      }
    }

    let pipChannel = FlutterMethodChannel(
      name: "com.felixvr.streampulse/pip",
      binaryMessenger: messenger
    )
    pipChannel.setMethodCallHandler { (call: FlutterMethodCall, result: @escaping FlutterResult) in
      if call.method == "isPipAvailable" {
        result(AVPictureInPictureController.isPictureInPictureSupported())
      } else if call.method == "startPip" || call.method == "stopPip" {
        result(AVPictureInPictureController.isPictureInPictureSupported())
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
