@testable import IOSScreens
import SharedFeatureArchiveEditorInterface
import Testing

/// 기록 시트 미리듣기 버튼 글자와 진행 시간(COM-009).
final class ArchiveEditorPreviewDisplayTests {
    @Test func 멈춰있을때_버튼은미리듣기이고시간이없는지() {
        // when / then
        let display = ArchiveEditorPreviewDisplay(.idle)
        #expect(display.title == "30초 미리듣기")
        #expect(display.timeText == nil)
        #expect(display.isEnabled)
    }

    @Test func 주소를찾는중일때_버튼을끄고불러오는중인지() {
        // when / then
        let display = ArchiveEditorPreviewDisplay(.loading)
        #expect(display.title == "불러오는 중")
        #expect(display.isEnabled == false)
    }

    @Test func 재생중일때_버튼은정지이고지난시간과남은시간을보이는지() {
        // when / then
        let display = ArchiveEditorPreviewDisplay(.playing(elapsed: 12.7))
        #expect(display.title == "정지")
        #expect(display.timeText == "0:12 / -0:18")
    }
}
