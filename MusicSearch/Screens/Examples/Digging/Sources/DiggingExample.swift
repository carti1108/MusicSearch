import IOSScreens
import RIBs
import RIBsUIKit
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedFeatureDigging
import SharedFeatureDiggingInterface
import SharedFeatureDiggingTesting
import SharedPresentationTesting
import SharedSearchDomain
import SharedSearchTesting
import UIKit

@MainActor
func makeExampleRootViewController() -> UIViewController {
    DiggingExample().makeRoot()
}

/// 디깅 화면만 띄운다(DIG-003). 네트워크 없이 가짜 카탈로그로 상황을 만든다. 담은 곡은 메뉴로 돌아와도 남는다.
@MainActor
final class DiggingExample: DiggingListener {
    private let parent = TestParentRouter()
    private let catalog = FakeMusicCatalog()
    private let artistCatalog = FakeArtistAlbumCatalog()
    private let genreCatalog = FakeGenreReleaseCatalog()
    private let archive = InMemoryArchiveRepository(items: [DiggingExampleData.record])
    private let crate = InMemoryCrateRepository()
    private lazy var builder = DiggingBuilder(
        dependency: FakeDiggingDependency(
            findReleaseUseCase: FindReleaseUseCaseImpl(catalog: catalog),
            linkReleaseUseCase: LinkReleaseUseCaseImpl(repository: archive),
            fetchArtistAlbumsUseCase: FetchArtistAlbumsUseCaseImpl(catalog: artistCatalog),
            fetchReleaseTracksUseCase: FetchAlbumTracksUseCaseImpl(catalog: catalog),
            searchSampleSourceUseCase: SearchSampleSourceUseCaseImpl(catalog: catalog),
            fetchGenreReleasesUseCase: FetchGenreReleasesUseCaseImpl(catalog: genreCatalog),
            fetchCrateUseCase: FetchCrateUseCaseImpl(crateRepository: crate, archiveRepository: archive),
            addCrateItemUseCase: AddCrateItemUseCaseImpl(
                repository: crate, idGenerator: SequentialArchiveItemIDGenerator(),
                calendar: FixedOffsetArchiveCalendar(offsetSeconds: 0, now: Timestamp(secondsSince1970: 0))
            ),
            audioPreviewPlayer: FakeAudioPreviewPlayer()
        ),
        viewFactory: IOSViewFactory()
    )
    private var digging: (any ViewableRouting)?
    private weak var navigation: UINavigationController?
    private weak var menu: ExampleMenuViewController?

    func makeRoot() -> UIViewController {
        let menu = ExampleMenuViewController(title: "디깅", items: [
            .init(title: "발매 자동 연결 · 샘플 원곡 있음") { self.open() },
            .init(title: "발매 후보 고르기") { self.open(releases: .success(DiggingExampleData.candidates)) },
            .init(title: "맞는 발매 없음") { self.open(releases: .success([])) },
            .init(title: "다른 앨범·샘플 원곡 0건") { self.open(albums: .success([]), tracks: .success([])) },
            .init(title: "발매 찾기 네트워크 실패") { self.open(releases: .failure(.unavailable)) },
            .init(title: "단서·수록곡 요청 한도 초과") {
                self.open(albums: .failure(.rateLimited), tracks: .failure(.rateLimited))
            },
            .init(title: "수록곡만 불러오기 실패") { self.open(albumTracks: .failure(.unavailable)) },
            .init(title: "장르 지도에서 시작 · 커버 넘기기") { self.open(from: DiggingExampleData.genre) },
            .init(title: "장르 지도에서 시작 · 발매 0건") { self.open(from: DiggingExampleData.genre, albums: .success([])) },
            .init(title: "장르 지도에서 시작 · 실패") {
                self.open(from: DiggingExampleData.genre, albums: .failure(.unavailable))
            },
        ])
        let navigation = UINavigationController(rootViewController: menu)
        // 실제 셸(RootViewController)과 같이 시스템 내비게이션 바와 뒤로 가기 제스처를 쓰지 않는다.
        navigation.setNavigationBarHidden(true, animated: false)
        navigation.interactivePopGestureRecognizer?.isEnabled = false
        self.menu = menu
        self.navigation = navigation
        return navigation
    }

    func didChangeArchive() { menu?.log("발매 연결 저장") }
    func didChangeCrate() { menu?.log("크레이트에 담기") }
    func didRequestCrate() { menu?.log("크레이트 열기") }

    func didCloseDigging() {
        guard let digging else { return }
        self.digging = nil
        parent.detach(digging)
        navigation?.popViewController(animated: true)
    }

    private func open(
        from origin: DiggingOrigin = .record(DiggingExampleData.record),
        releases: Result<[CatalogAlbum], MusicCatalogError> = .success(CatalogAlbum.mocks),
        albums: Result<[CatalogAlbum], MusicCatalogError> = .success(DiggingExampleData.artistAlbums),
        tracks: Result<[CatalogTrack], MusicCatalogError> = .success(CatalogTrack.mocks),
        albumTracks: Result<[CatalogTrack], MusicCatalogError> = .success(CatalogTrack.souvlakiTracks)
    ) {
        guard digging == nil, let navigation else { return }
        catalog.albumsResult = releases
        catalog.tracksResult = tracks
        catalog.albumTracksResult = albumTracks
        artistCatalog.result = albums
        genreCatalog.albumsResult = albums
        let router = builder.build(listener: self, origin: origin)
        parent.attach(router)
        navigation.pushViewController(router.viewControllable.uiviewController, animated: true)
        digging = router
    }
}

@MainActor
private enum DiggingExampleData {
    static let genre = DiggingOrigin.genre(name: "Shoegaze")
    static let record = ArchiveItem(
        id: ArchiveItemID("digging-sample"), kind: .track, title: "Alison", artist: "Slowdive", genreIDs: ["shoegaze"],
        rating: 4, listenDate: Timestamp(secondsSince1970: 0), albumTitle: "Souvlaki",
        sampleSource: SampleSource(artist: "my bloody valentine", title: "Sometimes")
    )
    static let candidates = [album("55", "Souvlaki", year: 1993), album("56", "Souvlaki", year: 2005)]
    static let artistAlbums = [
        album("60", "Just for a Day", year: 1991), album("66", "Pygmalion", year: 1995), album("77", "Slowdive", year: 2017),
    ]

    private static func album(_ id: String, _ title: String, year: Int) -> CatalogAlbum {
        CatalogAlbum(
            id: CatalogID(provider: "itunes", value: id), title: title, artist: "Slowdive",
            artistID: CatalogID(provider: "itunes", value: "528315"), releaseDate: CivilDate(year: year, month: 1, day: 1)
        )
    }
}
