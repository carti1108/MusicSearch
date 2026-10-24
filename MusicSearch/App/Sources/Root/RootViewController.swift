//
//  RootViewController.swift
//  MusicSearch
//
//  Created by Kiseok on 3/4/26.
//

import UIKit
import MicroRIBs
import MSDesignSystem

@MainActor
final class RootViewController: UITabBarController, RootPresentable, RootViewControllable {
	weak var listener: RootPresentableListener?

	override func viewDidLoad() {
		super.viewDidLoad()
		self.configureAppearance()
	}

	func setTabs(_ viewControllers: [UIViewController]) {
		self.viewControllers = viewControllers
	}

	private func configureAppearance() {
		let appearance = UITabBarAppearance()
		appearance.configureWithTransparentBackground()
		appearance.backgroundEffect = UIBlurEffect(style: .systemUltraThinMaterialDark)
		appearance.backgroundColor = DSColor.backgroundBase.uiColor.withAlphaComponent(0.55)
		appearance.shadowColor = DSColor.textPrimary.uiColor.withAlphaComponent(0.06)

		let normalColor = DSColor.tabBarNormal.uiColor
		let selectedColor = DSColor.tabBarSelected.uiColor
		[appearance.stackedLayoutAppearance, appearance.inlineLayoutAppearance, appearance.compactInlineLayoutAppearance].forEach {
			$0.normal.iconColor = normalColor
			$0.normal.titleTextAttributes = [.foregroundColor: normalColor]
			$0.selected.iconColor = selectedColor
			$0.selected.titleTextAttributes = [.foregroundColor: selectedColor]
		}

		self.tabBar.standardAppearance = appearance
		self.tabBar.scrollEdgeAppearance = appearance
		self.tabBar.tintColor = selectedColor
		self.tabBar.unselectedItemTintColor = normalColor
		self.tabBar.isTranslucent = true
		self.tabBar.layer.cornerRadius = 26
		self.tabBar.layer.masksToBounds = true
	}
}
