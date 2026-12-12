import Foundation
import IOSPlatform
import IOSScreens
import RIBs
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedCrateDomain
import SharedCrateTesting
import SharedFeatureGenreCrate
import SharedFeatureGenreCrateInterface
import SharedFeatureGenreCrateTesting
import SharedPresentationTesting
import SharedSearchData
import SharedSearchDomain
import SharedSearchInfrastructure
import UIKit

@MainActor private let example = GenreCrateExample()

@MainActor
func makeExampleRootViewController() -> UIViewController {
    example.makeRoot()
}

/// 크레이트 화면을 실제 곡 데이터로 띄운다(MAP-002). 미리듣기는 실제 iTunes Search와 AVPlayer로 재생한다(COM-009).
/// 하트·닫기는 메뉴의 마지막 이벤트로 보인다.
@MainActor
final class GenreCrateExample: GenreCrateListener {
    private let parent = TestParentRouter()
    private let archive = InMemoryArchiveRepository()
    private let calendar = FixedOffsetArchiveCalendar(offsetSeconds: 0)
    private let player = AudioPreviewPlayerImpl()
    private let findPreviewURL = FindPreviewURLUseCaseImpl(catalog: ITunesMusicCatalog(
        remote: ITunesRemoteDataSourceImpl(transport: HTTPTransportImpl(baseURL: IOSAppEnvironment.iTunesBaseURL)),
        deviceRegion: "KR"
    ))
    private var crate: (any ViewableRouting)?
    private weak var menu: ExampleMenuViewController?

    func makeRoot() -> UIViewController {
        let menu = ExampleMenuViewController(title: "크레이트", items: [
            .init(title: "커버 모두") { self.open(withoutSomeCovers: false) },
            .init(title: "커버 일부 없음") { self.open(withoutSomeCovers: true) },
            .init(title: "청음할 곡 없음") { self.open(crate: .failure(.tracksUnavailable(message: ""))) },
            .init(title: "연결 실패") { self.open(crate: .failure(.unreachable)) },
        ])
        self.menu = menu
        return menu
    }

    func didChangeArchive() {
        Task {
            let count = (try? await archive.fetchItems().count) ?? 0
            menu?.log("아카이브 변경 · \(count)곡")
        }
    }

    func didRequestOpenArchiveItem(_ item: ArchiveItem) {
        menu?.log("기존 기록 열기 · \(item.title)")
    }

    func didCloseGenreCrate() {
        guard let crate else { return }
        self.crate = nil
        parent.detach(crate)
        crate.viewControllable.uiviewController.dismiss(animated: true)
        menu?.log("닫기")
    }

    private func open(withoutSomeCovers: Bool) {
        open(crate: .success(GenreCrate(
            genre: GenreCrateExampleData.genre,
            tracks: GenreCrateExampleData.tracks(withoutSomeCovers: withoutSomeCovers)
        )))
    }

    private func open(crate result: Result<GenreCrate, BackendError>) {
        guard crate == nil, let menu else { return }
        let useCase = FetchGenreCrateUseCaseImpl(
            repository: FakeCrateRepository(crate: result), musicAppPreference: StubMusicAppPreference()
        )
        let dependency = FakeGenreCrateDependency(
            fetchGenreCrateUseCase: useCase,
            saveArchiveItemUseCase: SaveArchiveItemUseCaseImpl(
                repository: archive, idGenerator: SequentialArchiveItemIDGenerator(), calendar: calendar
            ),
            deleteArchiveItemUseCase: DeleteArchiveItemUseCaseImpl(repository: archive),
            fetchArchiveRecordIndexUseCase: FetchArchiveRecordIndexUseCaseImpl(repository: archive),
            archiveCalendar: calendar,
            findPreviewURLUseCase: findPreviewURL,
            audioPreviewPlayer: player
        )
        let router = GenreCrateBuilder(dependency: dependency, viewFactory: IOSViewFactory())
            .build(listener: self, genre: GenreCrateExampleData.genre, excluding: [])
        parent.attach(router)
        menu.present(router.viewControllable.uiviewController, animated: true)
        crate = router
    }
}
