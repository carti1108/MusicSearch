//
//  SeedTrackView.swift
//  MusicSearch
//
//  Created by Kiseok on 12/11/25.
//

import UIKit
import SwiftUI
import MSDesignSystem
import MSDomain

/// 디깅 기준 곡 카드. 화면은 `DSTrackCard` overlay large가 그리고, 탭은 이 뷰가 받는다.
final class SeedTrackView: UIView {
	private static let cardSize = DSTrackCard.frameSize(layout: .overlay, size: .large)

	var onTap: (() -> Void)?

	/// 콘텐츠 뷰는 처음 만든 설정과 같은 타입으로만 바꿀 수 있어서, 처음부터 카드 설정으로 만든다.
	private let cardView: UIView & UIContentView = SeedTrackView.cardConfiguration(title: "", subtitle: "", imageURL: nil)
		.makeContentView()

	override init(frame: CGRect) {
		super.init(frame: frame)
		self.setupUI()
		self.setupActions()
	}

	required init?(coder: NSCoder) { fatalError() }

	private func setupUI() {
		self.cardView.translatesAutoresizingMaskIntoConstraints = false
		self.addSubview(self.cardView)

		NSLayoutConstraint.activate([
			self.cardView.topAnchor.constraint(equalTo: self.topAnchor, constant: DSSpacing.md),
			self.cardView.bottomAnchor.constraint(equalTo: self.bottomAnchor, constant: -DSSpacing.md),
			self.cardView.centerXAnchor.constraint(equalTo: self.centerXAnchor),
			self.cardView.widthAnchor.constraint(equalToConstant: Self.cardSize.width),
			self.cardView.heightAnchor.constraint(equalToConstant: Self.cardSize.height)
		])
	}

	private func setupActions() {
		let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap))
		self.addGestureRecognizer(tapGesture)
		self.isUserInteractionEnabled = true
	}

	@objc
	private func handleTap() {
		self.onTap?()
	}

	func configure(with track: Track) {
		self.cardView.configuration = Self.cardConfiguration(title: track.title, subtitle: track.artist, imageURL: track.imageURL)
	}

	private static func cardConfiguration(title: String, subtitle: String, imageURL: URL?) -> UIHostingConfiguration<DSTrackCard, EmptyView> {
		UIHostingConfiguration {
			DSTrackCard(
				title: title,
				subtitle: subtitle,
				artwork: .remote(imageURL),
				layout: .overlay,
				size: .large
			)
		}
		.margins(.all, 0)
	}
}
