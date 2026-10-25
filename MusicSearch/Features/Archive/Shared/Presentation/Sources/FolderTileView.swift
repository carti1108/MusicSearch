//
//  FolderTileView.swift
//  MusicSearch
//
//  Created by Kiseok on 7/18/26.
//

import SwiftUI
import MSDesignSystem

public struct FolderTileView: View {
    static let iconSide: CGFloat = 32
    static let titleSpacing: CGFloat = 2

    public let title: String
    public let subtitle: String

    public init(title: String, subtitle: String) {
        self.title = title
        self.subtitle = subtitle
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.xs) {
            Rectangle()
                .fill(DSColor.surfaceBase.color)
                .aspectRatio(1, contentMode: .fit)
                .clipShape(.rect(cornerRadius: DSRadius.md))
                .overlay {
                    DSIcon.folder.image
                        .resizable()
                        .scaledToFit()
                        .frame(width: Self.iconSide, height: Self.iconSide)
                        .foregroundStyle(DSColor.surfaceOverlay.color)
                        .accessibilityHidden(true)
                }

            VStack(alignment: .leading, spacing: Self.titleSpacing) {
                Text(title)
                    .dsTypography(DSTypography.bodyMd)
                    .foregroundStyle(DSColor.textPrimary.color)
                Text(subtitle)
                    .dsTypography(DSTypography.labelSm)
                    .foregroundStyle(DSColor.textSecondary.color)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
