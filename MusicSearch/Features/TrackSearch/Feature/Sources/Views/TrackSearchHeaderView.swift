//
//  TrackSearchHeaderView.swift
//  MusicSearch
//

import SwiftUI
import Observation
import MSDesignSystem

/// UIKit 화면과 상단 검색창이 함께 보는 검색어.
@MainActor
@Observable
final class TrackSearchHeaderModel {
	var text = ""
}

/// `Discover` 제목, 검색창, 닫기 버튼.
struct TrackSearchHeaderView: View {
	static let title = "Discover"
	static let placeholder = "아티스트, 곡 제목 검색"
	static let closeAccessibilityLabel = "검색 닫기"

	@Binding private var text: String
	private let onSubmit: () -> Void
	private let onClose: () -> Void

	init(text: Binding<String>, onSubmit: @escaping () -> Void, onClose: @escaping () -> Void) {
		self._text = text
		self.onSubmit = onSubmit
		self.onClose = onClose
	}

	var body: some View {
		VStack(alignment: .leading, spacing: DSSpacing.md) {
			Text(Self.title)
				.dsTypography(DSTypography.displayLg)
				.foregroundStyle(DSColor.textPrimary.color)
				.accessibilityAddTraits(.isHeader)
			HStack(spacing: DSSpacing.xs) {
				DSSearchField(text: $text, placeholder: Self.placeholder, onSubmit: onSubmit)
				DSIconButton(.close, kind: .glass, accessibilityLabel: Self.closeAccessibilityLabel, action: onClose)
			}
		}
		.frame(maxWidth: .infinity, alignment: .leading)
	}
}

/// 모델의 검색어가 바뀔 때마다 `onTextChange`를 부른다.
struct TrackSearchHeaderContainer: View {
	@Bindable var model: TrackSearchHeaderModel
	let onTextChange: (String) -> Void
	let onSubmit: () -> Void
	let onClose: () -> Void

	var body: some View {
		TrackSearchHeaderView(text: $model.text, onSubmit: onSubmit, onClose: onClose)
			.onChange(of: model.text) { _, newValue in
				onTextChange(newValue)
			}
	}
}
