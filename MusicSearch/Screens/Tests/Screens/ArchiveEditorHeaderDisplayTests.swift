import Foundation
@testable import IOSScreens
import MSDesignSystem
import SharedArchiveDomain
import SharedCommonDomain
import Testing

/// 기록 편집 화면 위 커버 미리보기.
final class ArchiveEditorHeaderDisplayTests {
    @Test func 커버가없을때_미리보기는_없는지() {
        // given
        let draft = ArchiveItemDraft.new(listenDate: Timestamp(date: Date(timeIntervalSince1970: 0)))

        // when
        let source = draft.headerArtworkSource

        // then
        #expect(source == nil)
    }

    @Test func 커버주소가있을때_미리보기는_고해상도주소인지() {
        // given
        var draft = ArchiveItemDraft.new(listenDate: Timestamp(date: Date(timeIntervalSince1970: 0)))
        draft.artworkURL = "https://is1-ssl.mzstatic.com/a/100x100bb.jpg"

        // when
        let source = draft.headerArtworkSource

        // then
        #expect(source == .remote(URL(string: "https://is1-ssl.mzstatic.com/a/600x600bb.jpg")))
    }
}
