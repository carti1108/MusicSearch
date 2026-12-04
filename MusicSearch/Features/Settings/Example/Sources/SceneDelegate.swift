//
//  SceneDelegate.swift
//  MusicSearch
//
//  Created by Kiseok on 6/23/26.
//

import UIKit
import CartiRIBsConcurrency
import FeatureSettings
import FeatureSettingsInterface

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private var router: ViewableRouting?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        let window = UIWindow(windowScene: windowScene)
        // 앱은 다크 전용(UIUserInterfaceStyle Dark)이라 Example도 같은 모드로 띄운다.
        window.overrideUserInterfaceStyle = .dark
        self.window = window

        let demoListVC = DemoListViewController()
        let nav = UINavigationController(rootViewController: demoListVC)
        window.rootViewController = nav
        window.makeKeyAndVisible()
    }
}

