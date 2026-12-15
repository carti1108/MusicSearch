import SharedCommonDomain
import Testing

struct ListenLinkTests {
    @Test func 아이튠즈ID가있는곡일때_애플뮤직링크를만들면_곡화면으로가는지() {
        // given
        let target = ListenTarget(kind: .song, title: "Only Shallow", artist: "my bloody valentine", platformIDs: ["itunes": "1679849823"])

        // when
        let link = MusicApp.appleMusic.listenLink(for: target)

        // then
        #expect(link == TrackLink(url: "https://music.apple.com/song/1679849823", kind: .track))
    }

    @Test func 아이튠즈ID가있는앨범일때_애플뮤직링크를만들면_앨범화면으로가는지() {
        // given
        let target = ListenTarget(kind: .album, title: "Loveless", artist: "my bloody valentine", platformIDs: ["itunes": "1679849414"])

        // when
        let link = MusicApp.appleMusic.listenLink(for: target)

        // then
        #expect(link == TrackLink(url: "https://music.apple.com/album/1679849414", kind: .track))
    }

    @Test func 스포티파이ID가있는곡일때_스포티파이링크를만들면_곡화면으로가는지() {
        // given
        let target = ListenTarget(kind: .song, title: "Creep", artist: "Radiohead", platformIDs: ["spotify": "70LcF31zb1H0PyJoS1Sx1r"])

        // when
        let link = MusicApp.spotify.listenLink(for: target)

        // then
        #expect(link == TrackLink(url: "https://open.spotify.com/track/70LcF31zb1H0PyJoS1Sx1r", kind: .track))
    }

    @Test func 스포티파이ID가있는앨범일때_스포티파이링크를만들면_앨범화면으로가는지() {
        // given
        let target = ListenTarget(kind: .album, title: "OK Computer", artist: "Radiohead", platformIDs: ["spotify": "6dVIqQ8qmQ5GBnJ9shOYGE"])

        // when
        let link = MusicApp.spotify.listenLink(for: target)

        // then
        #expect(link == TrackLink(url: "https://open.spotify.com/album/6dVIqQ8qmQ5GBnJ9shOYGE", kind: .track))
    }

    @Test func 그앱ID가없을때_스포티파이링크를만들면_제목아티스트로검색하는지() {
        // given
        let target = ListenTarget(kind: .song, title: "Only Shallow", artist: "my bloody valentine", platformIDs: ["itunes": "1"])

        // when
        let link = MusicApp.spotify.listenLink(for: target)

        // then
        #expect(link == TrackLink(url: "https://open.spotify.com/search/Only%20Shallow%20my%20bloody%20valentine", kind: .search))
    }

    @Test func 그앱ID가없을때_애플뮤직링크를만들면_제목아티스트로검색하는지() {
        // given
        let target = ListenTarget(kind: .album, title: "Loveless", artist: "my bloody valentine", platformIDs: [:])

        // when
        let link = MusicApp.appleMusic.listenLink(for: target)

        // then
        #expect(link == TrackLink(url: "https://music.apple.com/search?term=Loveless%20my%20bloody%20valentine", kind: .search))
    }

    @Test func 한글과기호가있을때_검색링크를만들면_UTF8로인코딩하는지() {
        // given
        let target = ListenTarget(kind: .song, title: "새벽 & 비", artist: "검정치마", platformIDs: [:])

        // when
        let link = MusicApp.spotify.listenLink(for: target)

        // then
        #expect(link?.url == "https://open.spotify.com/search/%EC%83%88%EB%B2%BD%20%26%20%EB%B9%84%20%EA%B2%80%EC%A0%95%EC%B9%98%EB%A7%88")
    }

    @Test func 앞뒤공백이있거나한쪽이비었을때_검색링크를만들면_있는글자만쓰는지() {
        // given
        let target = ListenTarget(kind: .song, title: "  Creep ", artist: "", platformIDs: [:])

        // when
        let link = MusicApp.spotify.listenLink(for: target)

        // then
        #expect(link?.url == "https://open.spotify.com/search/Creep")
    }

    @Test func 제목과아티스트가모두비었을때_링크를만들면_없는지() {
        // given
        let target = ListenTarget(kind: .song, title: " ", artist: "", platformIDs: ["spotify": "abc"])

        // when
        let link = MusicApp.spotify.listenLink(for: target)

        // then
        #expect(link == nil)
    }
}
