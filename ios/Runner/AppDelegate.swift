import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // flutter_local_notifications: показывать напоминания о намазе, даже когда приложение открыто.
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    // Плагины регистрируются в SceneDelegate: при жизненном цикле сцен (обязателен с iOS 27 SDK)
    // окна и FlutterViewController здесь ещё нет.
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

/// Сцена приложения. Окно и FlutterViewController создаёт Main.storyboard
/// (UISceneStoryboardFile в Info.plist); здесь подключаем окно к AppDelegate и регистрируем плагины.
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard scene is UIWindowScene else { return }
    if let appDelegate = UIApplication.shared.delegate as? FlutterAppDelegate {
      appDelegate.window = window
    }
    if let controller = window?.rootViewController as? FlutterViewController {
      let engine: FlutterEngine? = controller.engine
      if let engine {
        GeneratedPluginRegistrant.register(with: engine)
      }
    }
  }
}
