//
//  RootViewController.swift
//  MusicSearch
//
//  Created by Kiseok on 3/4/26.
//

import UIKit
import CartiRIBsConcurrency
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

	/// 탭 바는 시스템 기본(Liquid Glass)을 따르고 선택·기본 색 토큰만 입힌다 (ADR-0009).
	private func configureAppearance() {
		self.tabBar.tintColor = DSColor.tabBarSelected.uiColor
		self.tabBar.unselectedItemTintColor = DSColor.tabBarNormal.uiColor
	}
}
