//
//  ArchiveFolderDetailView.swift
//  MusicSearch
//
//  Created by Kiseok on 7/16/26.
//

import SwiftUI
import ComposableArchitecture
import MSDesignSystem
import ArchiveDomain
import ArchiveSharedPresentation

public struct ArchiveFolderDetailView: View {
    @Bindable var store: StoreOf<ArchiveFolderDetailFeature>

    public init(store: StoreOf<ArchiveFolderDetailFeature>) {
        self.store = store
    }

    public var body: some View {
        ZStack {
            DSBlurredBackdrop(.dark)

            if let folders = store.folders {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: DSSpacing.md) {
                        ForEach(folders) { folder in
                            // Button이라 VoiceOver가 "버튼"으로 읽는다.
                            Button(action: { store.send(.folderTapped(folder)) }) {
                                FolderTileView(title: folder.title, subtitle: folder.subtitle)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(DSPressStyle())
                        }
                    }
                    .padding(.horizontal, DSSpacing.lg)
                    .padding(.top, DSSpacing.xs)
                }
            } else if let tracks = store.tracks {
                List {
                    ForEach(tracks) { track in
                        Button(action: {
                            store.send(.trackTapped(track))
                        }) {
                            ArchiveTrackRowView(track: track)
                        }
                        .buttonStyle(DSPressStyle())
                        .listRowBackground(Color.clear)
                        .listRowSeparator(Visibility.hidden)
                        .listRowInsets(EdgeInsets(top: 0, leading: DSSpacing.lg, bottom: DSSpacing.md, trailing: DSSpacing.lg))
                    }
                }
                .listStyle(.plain)
                .scrollIndicators(.hidden)
                .scrollContentBackground(.hidden)
            }

            if case .exporting(let progress) = store.exportState {
                DSColor.backgroundBase.color.opacity(DSBlurredBackdrop.overlayOpacity).ignoresSafeArea()
                VStack(spacing: DSSpacing.xs) {
                    DSLoadingIndicator()

                    Text("Spotify로 내보내는 중...")
                        .dsTypography(DSTypography.bodyLg)
                        .foregroundStyle(DSColor.textPrimary.color)

                    Text("\(progress.currentCount) / \(progress.totalCount) 곡 처리 완료")
                        .dsTypography(DSTypography.bodyMd)
                        .foregroundStyle(DSColor.textSecondary.color)
                }
                .padding(DSSpacing.xl)
                .dsSurface(.medium, cornerRadius: DSRadius.lg)
            }
        }
        .onAppear {
            store.send(.onAppear)
        }
        .navigationTitle(store.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let tracks = store.tracks, !tracks.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { store.send(.exportButtonTapped) }) {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
        }
        .alert($store.scope(state: \.alert, action: \.alert))
    }
}
