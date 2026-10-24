import Testing
@testable import MSDesignSystem

@Suite struct DSTrackRowTests {
    @Test func playingUsesMediumSurface() {
        #expect(DSTrackRow.surfaceStrength(for: .playing) == .medium)
    }

    @Test func savedUsesWeakSurface() {
        #expect(DSTrackRow.surfaceStrength(for: .saved) == .weak)
    }

    @Test(arguments: [
        (DSTrackPlaybackState.playing, true, DSTrackRowTrailing.equalizer),
        (.saved, true, .bookmark), (.default, true, .more), (.default, false, .none),
    ])
    func trailing(_ state: DSTrackPlaybackState, _ showsMore: Bool, _ expected: DSTrackRowTrailing) {
        #expect(DSTrackRowTrailing(state: state, showsMore: showsMore) == expected)
    }

    @Test func ratingHasOneDecimal() {
        #expect(DSTrackRow.formattedRating(3) == "3.0")
        #expect(DSTrackRow.formattedRating(4.5) == "4.5")
    }

    @Test func titleLineLimit() {
        #expect(DSTrackRow.titleLineLimit(isAccessibilitySize: false) == 1)
        #expect(DSTrackRow.titleLineLimit(isAccessibilitySize: true) == 2)
    }

    @Test func chartRowReadsRankFirst() {
        #expect(DSTrackRow.accessibilityText(title: "Beauty and a Beat", subtitle: "Justin Bieber", rank: 4, trend: .down(2), meta: nil, state: .default)
                == "4위, Beauty and a Beat, Justin Bieber, 2계단 하락")
    }

    @Test func archiveRowReadsMeta() {
        #expect(DSTrackRow.accessibilityText(title: "E85", subtitle: "Don Toliver", rank: nil, trend: nil, meta: DSTrackRowMeta(genre: "R&B", rating: 4.5), state: .saved)
                == "E85, Don Toliver, 장르 R&B, 평점 4.5, 보관됨")
    }
}
