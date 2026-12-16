import Foundation
@testable import IOSScreens
import SharedCommonDomain
import Testing

/// 다른 앱에서 듣기 메뉴 글자와 주소(ARC-023).
struct MusicAppDisplayTests {
    @Test func 스포티파이를고른곡일때_다른앱목록을만들면_애플뮤직유튜브뮤직멜론순서의듣기항목인지() {
        // given
        let target = ListenTarget(kind: .song, title: "Alison", artist: "Slowdive", platformIDs: ["itunes": "101"])

        // when
        let options = MusicAppDisplay.otherListenOptions(.spotify, target)

        // then
        #expect(options == [
            ListenOption(title: "Apple Music에서 듣기", url: URL(string: "https://music.apple.com/song/101")!),
            ListenOption(title: "YouTube Music에서 듣기", url: URL(string: "https://music.youtube.com/search?q=Alison%20Slowdive")!),
            ListenOption(title: "멜론에서 듣기", url: URL(string: "https://m2.melon.com/search/index.htm?kwd=Alison%20Slowdive")!),
        ])
    }

    @Test func 제목과아티스트가빈기록일때_다른앱목록을만들면_항목이없는지() {
        // given
        let target = ListenTarget(kind: .song, title: "", artist: "", platformIDs: [:])

        // when
        let options = MusicAppDisplay.otherListenOptions(.appleMusic, target)

        // then
        #expect(options.isEmpty)
    }
}
