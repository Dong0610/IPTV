//
//  IPTVApp.swift
//  IPTV
//
//  Created by Đông Đông on 28/2/26.
//
//
//  IPTVApp.swift
//  IPTV
//
//  Created by Đông Đông
//

import UIKit
import SwiftUI

// MARK: - AppDelegate

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        return true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        LanguageHelper.initLangDefault()
        let config = UISceneConfiguration(name: "Default", sessionRole: connectingSceneSession.role)
        config.delegateClass = SceneDelegate.self
        return config
    }
}

// MARK: - SceneDelegate

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        
        let window = UIWindow(windowScene: windowScene)
        let splash = SplashScreen()
        let nav = UINavigationController(rootViewController: splash)
        nav.setNavigationBarHidden(true, animated: false)

        window.rootViewController = nav
        window.makeKeyAndVisible()
        self.window = window
    }
}

// MARK: - Đổi root ViewController từ bất kỳ đâu

extension UIApplication {

    /// Đổi root ViewController (dùng khi chuyển flow, vd: Splash → Home)
    static func setRoot(_ vc: UIViewController, animated: Bool = true) {
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first?.windows.first
        else { return }

        let nav = UINavigationController(rootViewController: vc)
        nav.setNavigationBarHidden(true, animated: false)

        if animated {
            UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve) {
                window.rootViewController = nav
            }
        } else {
            window.rootViewController = nav
        }
    }
}
