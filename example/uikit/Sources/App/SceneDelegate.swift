//
//  SceneDelegate.swift
//  Sample-UIKit
//
//  Sets up the window, root navigation controller, and applies the appearance
//  override chosen in Settings (light/dark/system via overrideUserInterfaceStyle).
//

import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        let nav = UINavigationController(rootViewController: HomeViewController())
        nav.setNavigationBarHidden(true, animated: false)
        window.rootViewController = nav
        window.tintColor = DT.Colors.primary
        window.makeKeyAndVisible()
        self.window = window

        applyAppearance()
        NotificationCenter.default.addObserver(self, selector: #selector(applyAppearance),
                                               name: SettingsStore.didChange, object: nil)
    }

    @objc private func applyAppearance() {
        window?.overrideUserInterfaceStyle = SettingsStore.shared.appearance.uiStyle
    }
}
