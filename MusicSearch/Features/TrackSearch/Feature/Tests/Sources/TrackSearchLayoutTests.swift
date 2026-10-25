//
//  TrackSearchLayoutTests.swift
//  MusicSearchTests
//

import UIKit
import Testing
@testable import FeatureTrackSearch

@MainActor
@Suite struct TrackSearchLayoutTests {
	/// 상단(제목·검색창)이 내용 높이만큼만 차지하고 목록이 그 아래를 채워야 한다.
	@Test func headerHugsItsContent() {
		let viewController = TrackSearchViewController()
		let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 874))
		window.rootViewController = viewController
		window.makeKeyAndVisible()
		viewController.view.layoutIfNeeded()

		let headerHeight = viewController.headerHost.view.frame.height
		#expect(headerHeight > 0)
		#expect(headerHeight < 200)
	}
}
