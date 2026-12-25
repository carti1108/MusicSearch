@testable import IOSScreens
import SharedCommonDomain
import SharedFeatureDiggingInterface
import SharedSearchDomain
import Testing

private let pygmalion = CatalogAlbum(
    id: CatalogID(provider: "itunes", value: "66"), title: "Pygmalion", artist: "Slowdive",
    releaseDate: CivilDate(year: 1995, month: 2, day: 6), trackCount: 9
)

/// 디깅 화면 문구(DIG-003-J).
final class DiggingDisplayTests {
    @Test(arguments: [
        (DiggingFailure.unavailable, "불러오지 못했어요", "인터넷 연결을 확인하고 다시 시도해 주세요."),
        (.rateLimited, "요청이 많아 잠시 멈췄어요", "1분쯤 뒤에 다시 시도해 주세요."),
    ])
    func 단서를불러오지못했을때_안내는_정책문구와다시시도를보이는지(
        failure: DiggingFailure, title: String, message: String
    ) throws {
        // given / when
        let guide = try #require(DiggingGuide(.clues(selected: .artistAlbums, result: .failed(failure))))

        // then
        #expect(guide.title == title)
        #expect(guide.message == message)
        #expect(guide.retry == .clueRetryTapped)
    }

    @Test func 발매를찾지못하게막혔을때_안내는_발매찾기를다시시도하게하는지() throws {
        // given / when
        let guide = try #require(DiggingGuide(.linkFailed(.unavailable)))

        // then
        #expect(guide.retry == .linkRetryTapped)
    }

    @Test(arguments: [
        (DiggingEmptyReason.releaseNotFound, "다른 앨범을 찾지 못했어요"),
        (.noOtherAlbums, "다른 앨범이 없어요"),
        (.noSampleSource, "샘플 원곡을 적지 않았어요"),
        (.sampleSourceNotFound, "샘플 원곡을 찾지 못했어요"),
        (.noGenreReleases, "이 장르의 발매를 찾지 못했어요"),
    ])
    func 단서에볼것이없을때_안내는_이유를보이고다시시도는없는지(reason: DiggingEmptyReason, title: String) throws {
        // given / when
        let guide = try #require(DiggingGuide(.clues(selected: .artistAlbums, result: .empty(reason))))

        // then
        #expect(guide.title == title)
        #expect(guide.retry == nil)
    }

    @Test(arguments: [
        DiggingContent.choosingRelease([pygmalion]),
        .clues(selected: .artistAlbums, result: .loading),
        .clues(selected: .artistAlbums, result: .releases([DiggingRelease(album: pygmalion)])),
    ])
    func 목록이나로딩을보일때_안내가_없는지(content: DiggingContent) {
        // when / then
        #expect(DiggingGuide(content) == nil)
    }

    @Test func 발매연도와곡수를알때_발매둘째줄에_함께보이는지() {
        // when / then
        #expect(DiggingDisplay.releaseSubtitle(pygmalion) == "Slowdive · 1995 · 9곡")
    }

    @Test func 장르지도에서시작했을때_제목과출발점은_장르이름과장르지도인지() {
        // given
        let state = DiggingViewState(
            originTitle: "장르 지도", originArtist: "", content: .clues(selected: .genre("Shoegaze"), result: .loading)
        )

        // when / then
        #expect(DiggingDisplay.title(state) == "Shoegaze")
        #expect(DiggingDisplay.originText(state) == "장르 지도")
    }

    @Test func 기록에서시작했을때_제목과출발점은_디깅과곡아티스트인지() {
        // given
        let state = DiggingViewState(
            originTitle: "Alison", originArtist: "Slowdive", content: .clues(selected: .artistAlbums, result: .loading)
        )

        // when / then
        #expect(DiggingDisplay.title(state) == "디깅")
        #expect(DiggingDisplay.originText(state) == "Alison · Slowdive")
    }

    @Test(arguments: [(false, "앨범 커버, 50장 중 3번째"), (true, "Pygmalion, Slowdive")])
    func 커버를읽을때_들추기전이면_제목대신순서를읽는지(isExpanded: Bool, label: String) {
        // given
        let release = DiggingRelease(album: pygmalion, isExpanded: isExpanded)

        // when / then
        #expect(DiggingDisplay.coverLabel(release, position: 3, count: 50) == label)
    }
}
