//
//  TrackSearchLayoutTests.swift
//  MusicSearchTests
//

import UIKit
import Testing
@testable import FeatureTrackSearch

@MainActor
@Suite struct TrackSearchLayoutTests {
	/// 'Discover' 제목은 글자 높이만큼만 차지하고, 목록이 바로 아래를 채워야 한다.
	@Test func titleHugsItsText() {
		let viewController = TrackSearchViewController()
		let navigationController = UINavigationController(rootViewController: viewController)
		let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 874))
		window.rootViewController = navigationController
		window.makeKeyAndVisible()
		viewController.view.layoutIfNeeded()

		let label = viewController.titleLabel
		#expect(label.frame.height > 0)
		#expect(label.frame.height <= label.intrinsicContentSize.height + 1)
	}
}
