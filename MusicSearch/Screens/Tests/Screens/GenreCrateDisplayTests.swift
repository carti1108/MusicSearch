@testable import IOSScreens
import SharedCommonDomain
import SharedCrateDomain
import SharedFeatureGenreCrateInterface
import Testing

private let alison = CrateTrack(
    id: "t1", title: "Alison", artist: "Slowdive",
    imageURL: "https://i/large.jpg", thumbnailURL: "https://i/small.jpg", albumTitle: "Souvlaki"
)

private let machineGun = CrateTrack(id: "t2", title: "Machine Gun", artist: "Slowdive")

/// 크레이트 화면 내용 상태와 커버·이전/다음(MAP-002).
final class GenreCrateDisplayTests {
    @Test func 큰이미지가있을때_커버는_큰이미지인지() {
        #expect(alison.crateCoverURL?.absoluteString == "https://i/large.jpg")
    }

    @Test func 큰이미지가없을때_커버는_작은이미지인지() {
        let track = CrateTrack(id: "t2", title: "Only", artist: "Someone", thumbnailURL: "https://i/small.jpg")
        #expect(track.crateCoverURL?.absoluteString == "https://i/small.jpg")
    }

    @Test func 곡링크가있을때_외부앱주소는_그링크인지() {
        let track = CrateTrack(
            id: "t3", title: "Dorian", artist: "Men I Trust",
            link: TrackLink(url: "https://open.spotify.com/track/abc", kind: .track)
        )
        #expect(track.crateExternalURL?.absoluteString == "https://open.spotify.com/track/abc")
    }

    @Test func 곡링크가없을때_외부앱주소는_없는지() {
        #expect(alison.crateExternalURL == nil)
    }

    @Test func 웹이나음악앱이아닌스킴일때_외부앱주소는_없는지() {
        let track = CrateTrack(
            id: "t4", title: "X", artist: "Y", link: TrackLink(url: "javascript:alert(1)", kind: .track)
        )
        #expect(track.crateExternalURL == nil)
    }

    @Test func 가운데곡이있을때_다음곡은_바로뒤곡인지() {
        #expect([alison, machineGun].crateTrackID(from: "t1", by: 1) == "t2")
    }

    @Test func 가운데곡이마지막일때_다음곡은_없는지() {
        #expect([alison, machineGun].crateTrackID(from: "t2", by: 1) == nil)
    }

    @Test func 가운데곡이처음일때_이전곡은_없는지() {
        #expect([alison, machineGun].crateTrackID(from: "t1", by: -1) == nil)
    }

    @Test func 불러오는중일때_내용은_로딩인지() {
        #expect(GenreCrateContent(GenreCrateViewState(genreName: "Shoegaze", isLoading: true)) == .loading)
    }

    @Test func 안내문구가있을때_내용은_안내와다시시도여부인지() {
        let state = GenreCrateViewState(genreName: "Shoegaze", message: "크레이트를 불러오지 못했습니다.", isRetryAvailable: true)
        #expect(GenreCrateContent(state) == .message("크레이트를 불러오지 못했습니다.", isRetryAvailable: true))
    }

    @Test func 곡이있을때_내용은_곡목록인지() {
        #expect(GenreCrateContent(GenreCrateViewState(genreName: "Shoegaze", tracks: [alison])) == .tracks([alison]))
    }

    @Test func 미리듣기를12점7초재생했을때_지난시간은_0분12초인지() {
        #expect(GenreCratePreviewTime(elapsed: 12.7).elapsedText == "0:12")
    }

    @Test func 미리듣기를12점7초재생했을때_남은시간은_올려서0분18초인지() {
        #expect(GenreCratePreviewTime(elapsed: 12.7).remainingText == "-0:18")
    }

    @Test func 미리듣기를15초재생했을때_진행비율은_절반인지() {
        #expect(GenreCratePreviewTime(elapsed: 15).fraction == 0.5)
    }

    @Test func 진행시간이30초를넘었을때_진행비율은_1인지() {
        #expect(GenreCratePreviewTime(elapsed: 31).fraction == 1)
    }
}
