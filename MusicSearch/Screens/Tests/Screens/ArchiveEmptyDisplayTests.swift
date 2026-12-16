@testable import IOSScreens
import Testing

/// 빈 보관함 글자(ARC-008).
final class ArchiveEmptyDisplayTests {
    @Test func 기록이0건일때_빈화면글자는_정책문구인지() {
        // when / then
        #expect(ArchiveEmptyDisplay.title == "아직 남긴 기록이 없어요")
        #expect(ArchiveEmptyDisplay.message == "들은 곡이나 앨범을 검색해서 첫 기록을 남겨 보세요.")
        #expect(ArchiveEmptyDisplay.actionTitle == "기록 추가")
    }
}
