@testable import IOSScreens
import SharedArchiveDomain
import SharedPresentation
import Testing

/// 디깅·크레이트 곡 목록이 같이 쓰는 글자(COM-009, DIG-005-E).
final class TrackPreviewDisplayTests {
    @Test func 재생중인곡일때_정지표시와진행시간을보이는지() {
        // given / when
        let display = TrackPreviewDisplay(.playing("a", elapsed: 12.4), of: "a")

        // then
        #expect(display.indicator == .stop)
        #expect(display.timeText == "0:12 / -0:18")
    }

    @Test(arguments: [TrackPreview<String>.idle, .loading("b"), .playing("b", elapsed: 3)])
    func 다른곡을듣고있을때_재생표시만보이는지(preview: TrackPreview<String>) {
        // given / when
        let display = TrackPreviewDisplay(preview, of: "a")

        // then
        #expect(display.indicator == .play)
        #expect(display.timeText == nil)
    }

    @Test func 발견경로를보일때_출발점과단서를한줄로잇는지() {
        // given
        let path = DiscoveryPath(originTitle: "Alison", originArtist: "Slowdive", clue: "샘플 원곡")

        // when / then
        #expect(path.displayText == "Alison · Slowdive → 샘플 원곡")
        #expect(path.accessibilityText == "발견 경로, Alison, Slowdive에서 샘플 원곡")
    }

    @Test func 장르지도에서시작한발견경로일때_빈아티스트자리를_남기지않는지() {
        // given
        let path = DiscoveryPath(originTitle: "장르 지도", originArtist: "", clue: "Shoegaze")

        // when / then
        #expect(path.displayText == "장르 지도 → Shoegaze")
        #expect(path.accessibilityText == "발견 경로, 장르 지도에서 Shoegaze")
    }
}
