//
//  AddArchiveView.swift
//  MusicSearch
//
//  Created by Kiseok on 7/16/26.
//

import SwiftUI
import ComposableArchitecture
import PhotosUI
import MSDesignSystem
import FeatureArchiveTrackSearch

@MainActor
public struct AddArchiveView: View {
	private static let memoHeight: CGFloat = 100

	@Bindable var store: StoreOf<AddArchiveFeature>
	@State private var coverItem: PhotosPickerItem?

	public init(
		store: StoreOf<AddArchiveFeature>
	) {
		self.store = store
	}

	public var body: some View {
		NavigationStack {
			Form {
				self.coverImageSection
				self.basicInfoSection
				self.evaluationSection
				self.dateSection
				self.ratingAndMemoSection
			}
			.navigationTitle(self.store.isEditMode ? "기록 수정" : "새 기록 추가")
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				// 내비게이션 바는 시스템 기본(Liquid Glass). 비활성 표시는 .disabled가 맡는다 (ARC-001).
				ToolbarItem(placement: .topBarLeading) {
					Button("취소") { self.store.send(.closeButtonTapped) }
				}
				ToolbarItem(placement: .topBarTrailing) {
					Button("저장") {
						self.store.send(.saveButtonTapped)
					}
					.bold()
					.disabled(self.store.title.isEmpty || self.store.artist.isEmpty)
				}
			}
			.onAppear {
				self.store.send(.onAppear)
			}
			.alert($store.scope(state: \.alert, action: \.alert))
			.sheet(item: $store.scope(state: \.trackSearch, action: \.trackSearch)) { store in
				ArchiveTrackSearchView(store: store)
			}
		}
		.preferredColorScheme(.dark)
	}

	@ViewBuilder
	private var coverImageSection: some View {
		let coverImageData = self.store.coverImageData
		Section {
			HStack {
				Spacer()
				PhotosPicker(selection: $coverItem, matching: .images) {
					CoverPickerLabelView(coverImageData: coverImageData)
				}
				.task(id: self.coverItem) {
					if let data = try? await self.coverItem?.loadTransferable(type: Data.self) {
						self.store.send(.setCoverImageData(data))
					}
				}
				Spacer()
			}
			.padding(.vertical, DSSpacing.md)
			.listRowBackground(Color.clear)
		}
	}

	@ViewBuilder
	private var basicInfoSection: some View {
		Section(header: Text("기본 정보")) {
			if !self.store.isEditMode {
				Button("노래 검색하여 자동 입력하기", systemImage: "magnifyingglass") {
					self.store.send(.searchButtonTapped)
				}
				.foregroundStyle(DSColor.accentTint.color)
				.padding(.vertical, DSSpacing.xxs)
			}

			TextField("노래 제목", text: $store.title)
			TextField("아티스트", text: $store.artist)
			TextField("앨범명", text: $store.albumTitle)

			Picker("앨범 유형", selection: $store.albumType) {
				Text("정규").tag("정규")
				Text("싱글").tag("싱글")
				Text("EP").tag("EP")
				Text("기타").tag("기타")
			}

			VStack(alignment: .leading, spacing: DSSpacing.xs) {
				Text("장르")
					.dsTypography(DSTypography.bodyMd)
					.foregroundStyle(DSColor.textPrimary.color)

				if !self.store.genres.isEmpty {
					ScrollView(.horizontal, showsIndicators: false) {
						HStack(spacing: DSSpacing.xs) {
							ForEach(self.store.genres, id: \.self) { genre in
								DSChip(genre, kind: .input) {
									self.store.send(.removeGenre(genre))
								}
							}
						}
					}
				}

				TextField("장르 입력 (쉼표나 리턴으로 추가)", text: $store.genreInputText.sending(\.genreInputTextChanged))
					.onSubmit {
						self.store.send(.addGenre(self.store.genreInputText))
					}
					.onChange(of: self.store.genreInputText) { _, newValue in
						if newValue.hasSuffix(",") {
							let genre = String(newValue.dropLast())
							self.store.send(.addGenre(genre))
						}
					}

				if !self.store.recommendedGenres.isEmpty {
					ScrollView(.horizontal, showsIndicators: false) {
						HStack(spacing: DSSpacing.xs) {
							ForEach(self.store.recommendedGenres, id: \.self) { genre in
								Button(action: { self.store.send(.addGenre(genre)) }) {
									DSChip(genre, kind: .filter(isSelected: false))
								}
								.buttonStyle(DSPressStyle())
							}
						}
					}
				}
			}
			.padding(.vertical, DSSpacing.xxs)

			TextField("유통사", text: $store.distributor)
			TextField("레이블", text: $store.label)
		}
	}

	@ViewBuilder
	private var evaluationSection: some View {
		Section(header: Text("곡 전개 평가")) {
			Toggle("인트로가 좋았는가", isOn: $store.isIntroGood)
			Toggle("중반부까지 좋았는가", isOn: $store.isGoodUntilMiddle)
			Toggle("끝까지 좋았는가", isOn: $store.isGoodUntilEnd)
		}
	}

	@ViewBuilder
	private var dateSection: some View {
		Section(header: Text("날짜")) {
			Toggle("발매일 입력", isOn: $store.hasReleaseDate)
			if self.store.hasReleaseDate {
				DatePicker("발매일", selection: $store.releaseDate, displayedComponents: .date)
			}
			DatePicker("청취일", selection: $store.listenDate, displayedComponents: .date)
		}
	}

	@ViewBuilder
	private var ratingAndMemoSection: some View {
		Section(header: Text("나의 평점: \(self.store.rating, format: .number.precision(.fractionLength(1)))")) {
			Slider(value: $store.rating, in: 0...5, step: 0.5)
				.tint(DSColor.accentTint.color)
		}

		Section(header: Text("메모")) {
			TextEditor(text: $store.memo)
				.frame(height: Self.memoHeight)
		}
	}
}

@MainActor
private struct CoverPickerLabelView: View {
	static let side: CGFloat = 160
	static let placeholderIconSide: CGFloat = 40

	let coverImageData: Data?

	var body: some View {
		if let coverImageData, let uiImage = UIImage(data: coverImageData) {
			Image(uiImage: uiImage)
				.resizable()
				.scaledToFill()
				.frame(width: Self.side, height: Self.side)
				.clipShape(.rect(cornerRadius: DSRadius.md))
				.shadow(color: DSColor.cardShadow.color, radius: DSEffect.cardShadowRadius, x: 0, y: DSEffect.cardShadowY)
		} else {
			VStack(spacing: DSSpacing.xs) {
				Image(systemName: "photo.badge.plus")
					.resizable()
					.scaledToFit()
					.frame(width: Self.placeholderIconSide, height: Self.placeholderIconSide)
				Text("커버 이미지 추가")
					.dsTypography(DSTypography.labelSm)
			}
			.foregroundStyle(DSColor.textSecondary.color)
			.frame(width: Self.side, height: Self.side)
			.background(DSColor.surfaceBase.color)
			.clipShape(.rect(cornerRadius: DSRadius.md))
		}
	}
}
