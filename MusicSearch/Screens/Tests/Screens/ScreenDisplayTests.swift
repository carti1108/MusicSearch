import IOSScreens
import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureArchiveFolderDetailInterface
import Testing

private func item(albumTitle: String? = nil, rating: Double = 4.5) -> ArchiveItem {
    ArchiveItem(
        id: ArchiveItemID("a"), kind: .track, title: "Alison", artist: "Slowdive", rating: rating,
        listenDate: Timestamp(secondsSince1970: 0), albumTitle: albumTitle
    )
}

private let folder = FolderItem(title: "2026년 청취", subtitle: "2 곡", type: .listenYear(2026))
private let genreFolder = FolderItem(title: "shoegaze", subtitle: "1 곡", type: .genre(id: "shoegaze"))

/// 화면에 쓰는 문구와 필터 조작(screens.md).
final class ScreenDisplayTests {
    @Test func 앨범이름이있을때_부제는_아티스트와앨범인지() {
        #expect(item(albumTitle: "Souvlaki").subtitleText == "Slowdive · Souvlaki")
    }

    @Test func 앨범이름이없을때_부제는_아티스트인지() {
        #expect(item().subtitleText == "Slowdive")
    }

    @Test func 평점이있을때_평점문구는_별과소수한자리인지() {
        #expect(item(rating: 4).ratingText == "★ 4.0")
    }

    @Test func 내보내는중일때_진행문구는_현재와전체건수인지() {
        #expect(ArchiveExportState.exporting(ExportProgress(totalCount: 5, currentCount: 2)).progressText == "내보내는 중 2/5")
    }

    @Test func 대기중일때_진행문구는_없는지() {
        #expect(ArchiveExportState.idle.progressText == nil)
    }

    @Test func 스마트폴더가있을때_탭을고르면_그탭의폴더를돌려주는지() {
        // given
        let folders = SmartFolders(releaseYear: [], listenYear: [folder], genre: [genreFolder], rating: [])

        // when / then
        #expect(FolderTab.allCases.map(\.title) == ["발매연도", "청취연도", "장르별", "별점별", "태그별"])
        #expect(FolderTab.genre.folders(in: folders) == [genreFolder])
    }

    @Test func 태그폴더가있을때_태그탭을고르면_태그폴더를돌려주는지() {
        // given
        let tagFolder = FolderItem(title: "#새벽", subtitle: "1 곡", type: .tag("#새벽"))
        let folders = SmartFolders(releaseYear: [], listenYear: [], genre: [], rating: [], tag: [tagFolder])

        // when / then
        #expect(FolderTab.tag.folders(in: folders) == [tagFolder])
    }

    @Test func 태그를고른필터일때_종류나곡전개를바꾸면_태그가그대로인지() {
        // given
        let filter = ArchiveListFilter(tags: ["#새벽"])

        // when / then
        #expect(filter.with(kind: .album).tags == ["#새벽"])
        #expect(filter.with(progression: .intro, isOn: true).tags == ["#새벽"])
    }

    @Test func 필터가있을때_종류를바꾸면_나머지조건은그대로인지() {
        // given
        let filter = ArchiveListFilter(genreIDs: ["shoegaze"], requiresIntroGood: true)

        // when
        let changed = filter.with(kind: .album)

        // then
        #expect(changed == ArchiveListFilter(kind: .album, genreIDs: ["shoegaze"], requiresIntroGood: true))
    }

    @Test func 필터가있을때_곡전개조건을켜면_그조건만바뀌는지() {
        // given
        let filter = ArchiveListFilter(kind: .track)

        // when
        let changed = filter.with(progression: .goodUntilEnd, isOn: true)

        // then
        #expect(changed == ArchiveListFilter(kind: .track, requiresGoodUntilEnd: true))
    }

    @Test func 형태를고른앨범필터일때_곡전개를바꾸면_고른형태가그대로인지() {
        // given
        let filter = ArchiveListFilter(kind: .album, releaseTypes: [.ep])

        // when
        let changed = filter.with(progression: .intro, isOn: true)

        // then
        #expect(changed.releaseTypes == [.ep])
    }

    @Test func 형태를고른앨범필터일때_종류를전체로바꾸면_고른형태를비우는지() {
        // given
        let filter = ArchiveListFilter(kind: .album, releaseTypes: [.ep])

        // when
        let changed = filter.with(kind: .all)

        // then
        #expect(changed.releaseTypes.isEmpty)
    }

    @Test func 발매형태일때_이름은_싱글EP정규인지() {
        // when / then
        #expect(ReleaseType.allCases.map(\.title) == ["싱글", "EP", "정규"])
    }
}
