import SharedArchiveDomain
import SharedArchiveTesting
import Testing

/// 폴더의 곡 목록을 공유할 글(ARC-011).
struct ArchiveItemShareTextTests {
    @Test func 고른앱ID가있는곡일때_공유할글을만들면_제목아티스트와곡화면링크를한줄로쓰는지() {
        // given
        let items = [makeItem(id: "creep", title: "Creep", artist: "Radiohead", platformIDs: ["spotify": "70LcF31zb1H0PyJoS1Sx1r"])]

        // when
        let text = items.shareText(linkingTo: .spotify)

        // then
        #expect(text == "Creep - Radiohead https://open.spotify.com/track/70LcF31zb1H0PyJoS1Sx1r")
    }

    @Test func 고른앱ID가없는곡일때_공유할글을만들면_검색링크를쓰는지() {
        // given
        let items = [makeItem(id: "alison", title: "Alison", artist: "Slowdive", platformIDs: ["itunes": "101"])]

        // when
        let text = items.shareText(linkingTo: .spotify)

        // then
        #expect(text == "Alison - Slowdive https://open.spotify.com/search/Alison%20Slowdive")
    }

    @Test func 곡과앨범기록이섞여있을때_공유할글을만들면_목록순서대로한줄씩쓰는지() {
        // given
        let items = [
            makeItem(id: "souvlaki", kind: .album, title: "Souvlaki", artist: "Slowdive", platformIDs: ["itunes": "201"]),
            makeItem(id: "alison", title: "Alison", artist: "Slowdive", platformIDs: ["itunes": "101"]),
        ]

        // when
        let text = items.shareText(linkingTo: .appleMusic)

        // then
        #expect(text == """
        Souvlaki - Slowdive https://music.apple.com/album/201
        Alison - Slowdive https://music.apple.com/song/101
        """)
    }

    @Test func 폴더가비었을때_공유할글을만들면_없는지() {
        // given
        let items: [ArchiveItem] = []

        // when
        let text = items.shareText(linkingTo: .spotify)

        // then
        #expect(text == nil)
    }
}
