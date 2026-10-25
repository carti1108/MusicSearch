//
//  ArchiveDashboardCardsView.swift
//  MusicSearch
//
//  Created by Kiseok on 7/16/26.
//

import SwiftUI
import MSDesignSystem

public struct ArchiveDashboardCardsView: View {
    public let totalTracksCount: Int
    public let topGenreName: String

    public init(totalTracksCount: Int, topGenreName: String) {
        self.totalTracksCount = totalTracksCount
        self.topGenreName = topGenreName
    }

    public var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                Text("총 \(totalTracksCount) 곡을 기록했어요.")
                    .dsTypography(DSTypography.bodyMd)
                    .foregroundStyle(DSColor.textPrimary.color)
                Text("가장 즐겨듣는 장르: \(topGenreName)")
                    .dsTypography(DSTypography.labelSm)
                    .foregroundStyle(DSColor.textSecondary.color)
            }
            Spacer()
        }
        .padding(.horizontal, DSSpacing.lg)
        .padding(.vertical, DSSpacing.xs)
    }
}
