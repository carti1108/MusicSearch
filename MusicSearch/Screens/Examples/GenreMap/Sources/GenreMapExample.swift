import IOSPlatform
import IOSScreens
import RIBs
import RIBsUIKit
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCrateDomain
import SharedCrateTesting
import SharedFeatureGenreCrate
import SharedFeatureGenreCrateTesting
import SharedFeatureGenreMap
import SharedFeatureGenreMapInterface
import SharedFeatureGenreMapTesting
import SharedSearchDomain
import SharedSearchTesting
import SharedGenreMapDomain
import SharedPresentationTesting
import UIKit

/// 앱이 살아 있는 동안 RIB 부모와 리스너를 붙들어 둔다.
@MainActor private let example = GenreMapExample()

@MainActor
func makeExampleRootViewController() -> UIViewController {
    example.makeRoot()
}

/// 2D 장르 맵만 띄운다. 지도는 앱 내장 파일, 기록은 `ArchiveItem.mocks`다.
/// 크레이트는 아직 자리표시(#45)이고, "아카이브에서 보기"·아카이브하기는 메뉴의 마지막 이벤트로 보인다.
@MainActor
final class GenreMapExample: GenreMapListener {
    private enum Case {
        case archived
        case emptyArchive
        case loadFailed
    }

    private let parent = TestParentRouter()
    private var genreMap: (any ViewableRouting)?
    private weak var menu: ExampleMenuViewController?

    func makeRoot() -> UIViewController {
        let menu = ExampleMenuViewController(title: "2D 장르 맵", items: [
            .init(title: "지도 열기 · 기록 있음") { [weak self] in self?.open(.archived) },
            .init(title: "지도 열기 · 기록 0건") { [weak self] in self?.open(.emptyArchive) },
            .init(title: "지도 열기 · 불러오기 실패") { [weak self] in self?.open(.loadFailed) },
        ])
        self.menu = menu
        return menu
    }

    func didRequestEditArchiveItem(_ item: ArchiveItem) {
        menu?.log("기록 수정 · \(item.title)")
    }

    func didChangeArchive() {
        menu?.log("크레이트 하트로 아카이브 변경")
    }

    private func open(_ exampleCase: Case) {
        if let genreMap {
            parent.detach(genreMap)
        }
        let archive = InMemoryArchiveRepository()
        let calendar = FixedOffsetArchiveCalendar(offsetSeconds: 0)
        let builder = GenreMapBuilder(
            dependency: FakeGenreMapDependency(
                fetchGenreMapSnapshotUseCase: ExampleSnapshotUseCase(exampleCase: exampleCase),
                genreCrateBuilder: GenreCrateBuilder(
                    dependency: FakeGenreCrateDependency(
                        fetchGenreCrateUseCase: FetchGenreCrateUseCaseImpl(
                            repository: FakeCrateRepository(),
                            musicAppPreference: StubMusicAppPreference()
                        ),
                        saveArchiveItemUseCase: SaveArchiveItemUseCaseImpl(
                            repository: archive, idGenerator: SequentialArchiveItemIDGenerator(), calendar: calendar
                        ),
                        deleteArchiveItemUseCase: DeleteArchiveItemUseCaseImpl(repository: archive),
                        fetchArchiveRecordIndexUseCase: FetchArchiveRecordIndexUseCaseImpl(repository: archive),
                        archiveCalendar: calendar,
                        findPreviewURLUseCase: FindPreviewURLUseCaseImpl(catalog: FakeMusicCatalog()),
                        audioPreviewPlayer: FakeAudioPreviewPlayer()
                    ),
                    viewFactory: IOSViewFactory()
                )
            ),
            viewFactory: IOSViewFactory()
        )
        let router = builder.build(listener: self)
        parent.attach(router)
        genreMap = router
        // 시트로 띄워 아래로 내려 닫는다. 다음에 열 때 이전 RIB을 뗀다.
        menu?.present(router.viewControllable.uiviewController, animated: true)
    }

    /// 내장 지도로 판정한 결과를 돌려준다. 실패 경우는 오류를 던진다.
    private final class ExampleSnapshotUseCase: FetchGenreMapSnapshotUseCase {
        private let exampleCase: Case

        init(exampleCase: Case) {
            self.exampleCase = exampleCase
        }

        func execute() async throws -> GenreMapSnapshot {
            let items: [ArchiveItem]
            switch exampleCase {
            case .archived: items = ArchiveItem.mocks
            case .emptyArchive: items = []
            case .loadFailed: throw ExampleError.unavailable
            }
            let tiers = ClassifyGenreMapUseCaseImpl().execute(nodes: BundledGenreMap.nodes(), items: items)
            return GenreMapSnapshot(tiers: tiers, items: items)
        }
    }

    private enum ExampleError: Error {
        case unavailable
    }
}
