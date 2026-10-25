//
//  SettingsView.swift
//  MusicSearch
//
//  Created by Kiseok on 6/17/26.
//

import SwiftUI
import ComposableArchitecture
import MSDesignSystem

public struct SettingsView: View {
    @Bindable var store: StoreOf<SettingsFeature>

    public init(store: StoreOf<SettingsFeature>) {
        self.store = store
    }

    public var body: some View {
        List {
            Section(header: Text("계정 연동")) {
                switch store.spotifyState {
                case .disconnected:
                    Button(action: {
                        store.send(.loginTapped)
                    }) {
                        HStack {
                            DSIcon.note.image
                                .foregroundStyle(DSColor.brandSpotify.color)
                            Text("Spotify 계정 연동")
                                .dsTypography(DSTypography.bodyMd)
                                .foregroundStyle(DSColor.textPrimary.color)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(DSColor.textSecondary.color)
                                .accessibilityHidden(true)
                        }
                    }
                    .listRowBackground(DSColor.surfaceRaised.color)
                case .connected(let name, let imageURL):
                    VStack(alignment: .leading, spacing: DSSpacing.md) {
                        HStack(spacing: DSSpacing.md) {
                            SpotifyProfileImage(name: name, imageURL: imageURL)

                            VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                                Text(name)
                                    .dsTypography(DSTypography.headlineMd)
                                    .foregroundStyle(DSColor.textPrimary.color)
                                HStack(spacing: DSSpacing.xxs) {
                                    DSIcon.check.image
                                        .accessibilityHidden(true)
                                    Text("Connected")
                                        .dsTypography(DSTypography.labelSm)
                                }
                                .foregroundStyle(DSColor.brandSpotify.color)
                            }
                            Spacer()
                        }

                        // SET-001: 확인 팝업 없이 즉시 해제
                        DSButton("연동 해제", kind: .destructive) {
                            store.send(.disconnectTapped)
                        }
                        .buttonStyle(.borderless)
                    }
                    .padding(.vertical, DSSpacing.xs)
                    .listRowBackground(DSColor.surfaceRaised.color)
                }
            }
        }
        .navigationTitle("설정")
        .listStyle(.insetGrouped)
        .scrollIndicators(.hidden)
        .scrollContentBackground(.hidden)
        .background(DSBlurredBackdrop(.dark))
        .onAppear {
            store.send(.onAppear)
        }
    }
}

/// Spotify 프로필 사진. 사진이 없으면 이름 첫 글자를 보여 준다 (SET-001).
private struct SpotifyProfileImage: View {
    let name: String
    let imageURL: URL?

    var body: some View {
        Group {
            if let imageURL {
                DSArtwork(.remote(imageURL), size: .compact)
            } else {
                Text(String(name.prefix(1)))
                    .dsTypography(DSTypography.titleMd)
                    .foregroundStyle(DSColor.textPrimary.color)
                    .frame(width: DSSize.artworkCompact, height: DSSize.artworkCompact)
                    .background(DSColor.surfaceOverlay.color)
            }
        }
        .clipShape(Circle())
        .accessibilityHidden(true)
    }
}
