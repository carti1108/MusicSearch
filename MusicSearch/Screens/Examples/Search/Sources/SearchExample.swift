import IOSScreens
import RIBs
import RIBsUIKit
import SharedFeatureSearch
import SharedFeatureSearchInterface
import SharedFeatureSearchTesting
import SharedPresentationTesting
import SharedSearchDomain
import SharedSearchTesting
import SharedTimeInfrastructure
import UIKit

@MainActor
func makeExampleRootViewController() -> UIViewController {
    SearchExample().makeRoot()
}

/// 곡·앨범 검색만 띄운다. 실제 앱처럼 내비게이션에 쌓고, 고르기·직접 입력은 이벤트 기록으로 보인다.
@MainActor
final class SearchExample: SearchListener {
    private let parent = TestParentRouter()
    private let searchCatalog = StubSearchCatalogUseCase()
    private lazy var builder = SearchBuilder(
        dependency: FakeSearchDependency(searchCatalogUseCase: searchCatalog, sleeper: TaskSleeper()),
        viewFactory: IOSViewFactory()
    )
    private var search: (any ViewableRouting)?
    private weak var navigation: UINavigationController?
    private weak var menu: ExampleMenuViewController?

    func makeRoot() -> UIViewController {
        let menu = ExampleMenuViewController(title: "곡·앨범 검색", items: [
            .init(title: "검색 열기 · 결과 있음") { self.open(.success(SearchExampleData.result)) },
            .init(title: "검색 열기 · 결과 없음") { self.open(.success(CatalogSearchResult())) },
            .init(title: "검색 열기 · 연결 실패") { self.open(.failure(.unavailable)) },
        ])
        let navigation = UINavigationController(rootViewController: menu)
        // 실제 셸(RootViewController)과 같이 시스템 내비게이션 바와 뒤로 가기 제스처를 쓰지 않는다.
        navigation.setNavigationBarHidden(true, animated: false)
        navigation.interactivePopGestureRecognizer?.isEnabled = false
        self.menu = menu
        self.navigation = navigation
        return navigation
    }

    func didSelectTrack(_ track: CatalogTrack) {
        menu?.log("곡 선택 · \(track.title)")
    }

    func didSelectAlbum(_ album: CatalogAlbum) {
        menu?.log("앨범 선택 · \(album.title)")
    }

    func didRequestManualEntry() {
        menu?.log("직접 입력")
    }

    func didCloseSearch() {
        guard let search else { return }
        self.search = nil
        parent.detach(search)
        navigation?.popViewController(animated: true)
        menu?.log("뒤로")
    }

    private func open(_ result: Result<CatalogSearchResult, MusicCatalogError>) {
        guard search == nil, let navigation else { return }
        searchCatalog.result = result
        let router = builder.build(listener: self)
        parent.attach(router)
        navigation.pushViewController(router.viewControllable.uiviewController, animated: true)
        search = router
    }
}
