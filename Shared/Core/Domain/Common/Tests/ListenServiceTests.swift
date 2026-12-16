import SharedCommonDomain
import Testing

struct ListenServiceTests {
    @Test func 곡기록일때_유튜브뮤직링크를만들면_제목아티스트검색화면으로가는지() {
        // given
        let target = ListenTarget(kind: .song, title: "Alison", artist: "Slowdive", platformIDs: [:])

        // when
        let link = ListenService.youtubeMusic.listenLink(for: target)

        // then
        #expect(link == TrackLink(url: "https://music.youtube.com/search?q=Alison%20Slowdive", kind: .search))
    }

    @Test func 곡기록일때_멜론링크를만들면_제목아티스트검색화면으로가는지() {
        // given
        let target = ListenTarget(kind: .song, title: "Alison", artist: "Slowdive", platformIDs: [:])

        // when
        let link = ListenService.melon.listenLink(for: target)

        // then
        #expect(link == TrackLink(url: "https://m2.melon.com/search/index.htm?kwd=Alison%20Slowdive", kind: .search))
    }

    @Test func 다른앱ID만있는기록일때_유튜브뮤직링크를만들면_검색화면으로가는지() {
        // given
        let target = ListenTarget(kind: .album, title: "Souvlaki", artist: "Slowdive", platformIDs: ["spotify": "abc", "itunes": "123"])

        // when
        let link = ListenService.youtubeMusic.listenLink(for: target)

        // then
        #expect(link == TrackLink(url: "https://music.youtube.com/search?q=Souvlaki%20Slowdive", kind: .search))
    }

    @Test func 한글제목기록일때_멜론링크를만들면_UTF8로인코딩하는지() {
        // given
        let target = ListenTarget(kind: .song, title: "밤양갱", artist: "비비", platformIDs: [:])

        // when
        let link = ListenService.melon.listenLink(for: target)

        // then
        #expect(link?.url == "https://m2.melon.com/search/index.htm?kwd=%EB%B0%A4%EC%96%91%EA%B0%B1%20%EB%B9%84%EB%B9%84")
    }

    @Test func 제목과아티스트가빈기록일때_유튜브뮤직링크를만들면_링크가없는지() {
        // given
        let target = ListenTarget(kind: .song, title: " ", artist: "", platformIDs: [:])

        // when
        let link = ListenService.youtubeMusic.listenLink(for: target)

        // then
        #expect(link == nil)
    }

    @Test func 스포티파이를골랐을때_다른앱목록을만들면_고른앱을뺀나머지를정한순서로주는지() {
        // given
        let app = MusicApp.spotify

        // when
        let others = ListenService.others(than: app)

        // then
        #expect(others == [.appleMusic, .youtubeMusic, .melon])
    }

    @Test func 애플뮤직을골랐을때_다른앱목록을만들면_고른앱을뺀나머지를정한순서로주는지() {
        // given
        let app = MusicApp.appleMusic

        // when
        let others = ListenService.others(than: app)

        // then
        #expect(others == [.spotify, .youtubeMusic, .melon])
    }
}
