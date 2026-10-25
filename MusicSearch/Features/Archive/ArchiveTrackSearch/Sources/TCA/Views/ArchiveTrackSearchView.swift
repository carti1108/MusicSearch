//
//  ArchiveTrackSearchView.swift
//  MusicSearch
//
//  Created by Kiseok on 7/16/26.
//

import SwiftUI
import ComposableArchitecture
import MSDesignSystem
import MSDomain

public struct ArchiveTrackSearchView: View {
	@Bindable var store: StoreOf<ArchiveTrackSearchFeature>
	@Environment(\.dismiss) var dismiss

	public init(store: StoreOf<ArchiveTrackSearchFeature>) {
		self.store = store
	}

	public var body: some View {
		NavigationStack {
			VStack(spacing: 0) {
				if store.isLoading {
					DSLoadingIndicator()
						.padding(DSSpacing.md)
					Spacer()
				} else if store.results.isEmpty && !store.query.isEmpty {
					DSEmptyState(icon: .search, title: "검색 결과가 없습니다.")
						.padding(DSSpacing.md)
					Spacer()
				} else {
					ScrollView(showsIndicators: false) {
						LazyVStack(spacing: DSSpacing.sm) {
							ForEach(store.results, id: \.id) { track in
								Button(action: {
									store.send(.trackSelected(track))
								}) {
									DSTrackRow(
										title: track.title,
										subtitle: track.artist,
										artwork: .remote(track.imageURL),
										size: .compact,
										showsMore: false
									)
								}
								.buttonStyle(DSPressStyle())
							}
						}
						.padding(.horizontal, DSSpacing.md)
						.padding(.bottom, DSSpacing.lg)
					}
					.scrollDismissesKeyboard(.immediately)
				}
			}
			.background(DSBlurredBackdrop(.dark))
			// 시스템 검색바 (ADR-0009). 지우기(×)는 query를 비우고, 리듀서가 결과·로딩·검색을 정리한다.
			.searchable(
				text: $store.query,
				placement: .navigationBarDrawer(displayMode: .always),
				prompt: "곡 제목, 아티스트 검색"
			)
			.textInputAutocapitalization(.never)
			.autocorrectionDisabled()
			.navigationTitle("곡 검색")
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .topBarLeading) {
					Button("취소") {
						store.send(.closeButtonTapped)
						dismiss()
					}
				}
			}
			.onAppear {
				store.send(.onAppear)
			}
		}
		.preferredColorScheme(.dark)
	}
}
