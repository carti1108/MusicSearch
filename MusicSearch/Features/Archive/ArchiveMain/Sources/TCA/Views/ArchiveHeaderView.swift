//
//  ArchiveHeaderView.swift
//  MusicSearch
//
//  Created by Kiseok on 7/16/26.
//

import SwiftUI
import MSDesignSystem

public struct ArchiveHeaderView: View {
    public let onSearchTapped: () -> Void
    public let onFolderTapped: () -> Void

    public init(onSearchTapped: @escaping () -> Void, onFolderTapped: @escaping () -> Void) {
        self.onSearchTapped = onSearchTapped
        self.onFolderTapped = onFolderTapped
    }

    public var body: some View {
        HStack {
            Text("Archive")
                .dsTypography(DSTypography.displayLg)
                .foregroundStyle(DSColor.textPrimary.color)
                .accessibilityAddTraits(.isHeader)

            Spacer()

            HStack(spacing: DSSpacing.xs) {
                DSIconButton(.search, kind: .glass, accessibilityLabel: "음악 검색", action: onSearchTapped)
                DSIconButton(.folder, kind: .glass, accessibilityLabel: "폴더 보기", action: onFolderTapped)
            }
        }
        .padding(.horizontal, DSSpacing.lg)
        .padding(.top, DSSpacing.lg)
        .padding(.bottom, DSSpacing.xs)
    }
}
