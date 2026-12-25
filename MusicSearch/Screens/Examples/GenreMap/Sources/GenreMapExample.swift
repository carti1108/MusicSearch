import IOSPlatform
import IOSScreens
import RIBs
import RIBsUIKit
import SharedArchiveDomain
import SharedArchiveTesting
import SharedFeatureGenreMap
import SharedFeatureGenreMapInterface
import SharedFeatureGenreMapTesting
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
/// 전체 세부장르를 그린다(MAP-001). 기록 수정과 디깅 요청은 메뉴의 마지막 이벤트로 보인다.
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
            .init(title: "지도 열기 · 다크 모드") { [weak self] in self?.open(.archived, style: .dark) },
        ])
        self.menu = menu
        return menu
    }

    func didRequestEditArchiveItem(_ item: ArchiveItem) {
        menu?.log("기록 수정 · \(item.title)")
    }

    func didRequestDigging(inGenre genreName: String) {
        menu?.log("여기서 디깅 · \(genreName)")
    }

    /// `style`을 주면 기기 모드와 상관없이 그 화면 모드로 띄운다.
    private func open(_ exampleCase: Case, style: UIUserInterfaceStyle = .unspecified) {
        if let genreMap {
            parent.detach(genreMap)
        }
        let builder = GenreMapBuilder(
            dependency: FakeGenreMapDependency(
                fetchGenreMapSnapshotUseCase: ExampleSnapshotUseCase(exampleCase: exampleCase)
            ),
            viewFactory: IOSViewFactory()
        )
        let router = builder.build(listener: self)
        parent.attach(router)
        genreMap = router
        // 시트로 띄워 아래로 내려 닫는다. 다음에 열 때 이전 RIB을 뗀다.
        let controller = router.viewControllable.uiviewController
        controller.overrideUserInterfaceStyle = style
        menu?.present(controller, animated: true)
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
