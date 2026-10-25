//
//  MusicDiggingLayoutTests.swift
//  MusicSearchTests
//

import UIKit
import Testing
import MSDesignSystem
import MSDomain
@testable import FeatureMusicDigging

@MainActor
@Suite struct MusicDiggingLayoutTests {
	private func loadedViewController() -> MusicDiggingViewController {
		let viewController = MusicDiggingViewController()
		let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 874))
		window.rootViewController = viewController
		window.makeKeyAndVisible()
		viewController.view.layoutIfNeeded()
		return viewController
	}

	/// 캐러셀 높이는 overlay medium 카드(220×260) 높이와 같다.
	@Test func carouselMatchesMediumCard() {
		let card = DSTrackCard.frameSize(layout: .overlay, size: .medium)
		#expect(self.loadedViewController().collectionView.frame.height == card.height)
	}

	/// 시드 영역은 overlay large 카드(300×250)에 위아래 여백만 더한다.
	@Test func seedMatchesLargeCard() {
		let card = DSTrackCard.frameSize(layout: .overlay, size: .large)
		#expect(self.loadedViewController().seedTrackView.frame.height == card.height + DSSpacing.md * 2)
	}

	/// 시드가 바뀔 때마다 카드를 다시 설정해도 멈추지 않는다.
	@Test func seedCanBeConfiguredRepeatedly() {
		let viewController = self.loadedViewController()
		viewController.updateSeedTrack(Track(title: "Seed", artist: "Muse", imageURL: nil))
		viewController.updateSeedTrack(Track(title: "Next", artist: "aespa", imageURL: nil))
		#expect(viewController.seedTrackView.frame.height > 0)
	}
}
