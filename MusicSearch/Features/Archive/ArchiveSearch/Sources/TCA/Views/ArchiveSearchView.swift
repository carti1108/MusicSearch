//
//  ArchiveSearchView.swift
//  MusicSearch
//
//  Created by Kiseok on 7/16/26.
//

import SwiftUI
import ComposableArchitecture
import MSDesignSystem
import ArchiveDomain
import ArchiveSharedPresentation

public struct ArchiveSearchView: View {
    @Bindable var store: StoreOf<ArchiveSearchFeature>

    public init(store: StoreOf<ArchiveSearchFeature>) {
        self.store = store
    }

    public var body: some View {
        ZStack {
            DSBlurredBackdrop(.dark)
            VStack(alignment: .leading, spacing: DSSpacing.lg) {
                DSSearchField(text: $store.searchText, placeholder: "곡명, 아티스트 또는 장르 검색")
                    .padding(.horizontal, DSSpacing.lg)
                    .padding(.top, DSSpacing.lg)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: DSSpacing.xl) {
                        if !store.recentSearches.isEmpty {
                            self.recentSearchesSection
                        }

                        if !store.recommendedTracks.isEmpty {
                            self.resultsSection
                        } else if !store.searchText.isEmpty {
                            DSEmptyState(icon: .search, title: "검색 결과가 없습니다.")
                                .frame(maxWidth: .infinity)
                                .padding(.top, DSSpacing.lg)
                        }
                    }
                    .padding(.horizontal, DSSpacing.lg)
                    .padding(.bottom, DSSpacing.xxl)
                }
            }
        }
        .onAppear {
            store.send(.onAppear)
        }
    }

    private var recentSearchesSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.md) {
            DSSectionHeader("최근 검색어", action: .text("지우기") {
                store.send(.clearRecentSearches)
            })

            VStack(spacing: DSSpacing.xs) {
                ForEach(store.recentSearches, id: \.self) { term in
                    RecentSearchRow(term: term) {
                        store.send(.removeRecentSearch(term))
                    }
                }
            }
        }
    }

    private var resultsSection: some View {
        VStack(alignment: .leading, spacing: DSSpacing.md) {
            DSSectionHeader("검색 결과")

            VStack(spacing: DSSpacing.sm) {
                ForEach(store.recommendedTracks, id: \.id) { track in
                    Button(action: {
                        store.send(.trackTapped(track))
                    }) {
                        ArchiveTrackRowView(track: track)
                    }
                    .buttonStyle(DSPressStyle())
                }
            }
        }
    }
}

/// 최근 검색어 한 줄. 오른쪽 X로 지운다.
private struct RecentSearchRow: View {
    static let iconSide: CGFloat = 16

    let term: String
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: DSSpacing.sm) {
            Image(systemName: "clock")
                .foregroundStyle(DSColor.textSecondary.color)
                .accessibilityHidden(true)
            Text(term)
                .dsTypography(DSTypography.bodyLg)
                .foregroundStyle(DSColor.textPrimary.color)
            Spacer()
            Button(action: onRemove) {
                DSIcon.close.image
                    .resizable()
                    .scaledToFit()
                    .frame(width: Self.iconSide, height: Self.iconSide)
                    .foregroundStyle(DSColor.textSecondary.color)
                    .frame(width: DSSize.touchTarget, height: DSSize.touchTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(DSPressStyle())
            .accessibilityLabel("\(term) 삭제")
        }
    }
}
