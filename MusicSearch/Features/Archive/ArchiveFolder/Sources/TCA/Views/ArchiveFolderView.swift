//
//  ArchiveFolderView.swift
//  MusicSearch
//
//  Created by Kiseok on 7/16/26.
//

import SwiftUI
import ComposableArchitecture
import MSDesignSystem
import ArchiveDomain
import ArchiveSharedPresentation

public struct ArchiveFolderView: View {
    @Bindable var store: StoreOf<ArchiveFolderFeature>

    public init(store: StoreOf<ArchiveFolderFeature>) {
        self.store = store
    }

    private var currentFolders: [FolderItem] {
        switch store.selectedTab {
        case 0: return store.releaseYearFolders
        case 1: return store.listenYearFolders
        case 2: return store.genreFolders
        case 3: return store.ratingFolders
        default: return []
        }
    }

    public var body: some View {
        ZStack {
            DSBlurredBackdrop(.dark)
            VStack(spacing: 0) {
                Picker("Folders", selection: $store.selectedTab) {
                    Text("발매연도").tag(0)
                    Text("청취연도").tag(1)
                    Text("장르별").tag(2)
                    Text("별점별").tag(3)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, DSSpacing.lg)
                .padding(.top, DSSpacing.xs)
                .padding(.bottom, DSSpacing.lg)

                ScrollView(showsIndicators: false) {
                    if currentFolders.isEmpty {
                        DSEmptyState(icon: .folder, title: "폴더가 없습니다.")
                            .frame(maxWidth: .infinity)
                            .padding(.top, DSSpacing.xxl)
                    } else {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: DSSpacing.md) {
                            ForEach(currentFolders) { folder in
                                // Button이라 VoiceOver가 "버튼"으로 읽는다.
                                Button(action: { store.send(.folderTapped(folder)) }) {
                                    FolderTileView(title: folder.title, subtitle: folder.subtitle)
                                        .contentShape(Rectangle())
                                }
                                .buttonStyle(DSPressStyle())
                            }
                        }
                        .padding(.horizontal, DSSpacing.lg)
                    }
                }
            }
        }
        .onAppear {
            store.send(.onAppear)
        }
    }
}
