import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import Testing

/// 외부 발매 ID와 곡 ID를 `platformIDs`에 함께 둔다(ARC-023, DIG-006-E).
struct PlatformIDKeyTests {
    @Test func 곡기록에발매ID도있을때_애플뮤직으로열면_곡ID로곡화면을여는지() {
        // given
        let item = makeItem(id: "alison", platformIDs: ["itunes": "101", PlatformIDKey.release(provider: "itunes"): "55"])

        // when
        let link = ListenService.appleMusic.listenLink(for: item.listenTarget)

        // then
        #expect(link == TrackLink(url: "https://music.apple.com/song/101", kind: .track))
    }

    @Test func 곡기록에발매ID만있을때_애플뮤직으로열면_발매ID를쓰지않고검색을여는지() {
        // given
        let item = makeItem(
            id: "alison", title: "Alison", artist: "Slowdive", platformIDs: [PlatformIDKey.release(provider: "itunes"): "55"]
        )

        // when
        let link = ListenService.appleMusic.listenLink(for: item.listenTarget)

        // then
        #expect(link == TrackLink(url: "https://music.apple.com/search?term=Alison%20Slowdive", kind: .search))
    }
}
