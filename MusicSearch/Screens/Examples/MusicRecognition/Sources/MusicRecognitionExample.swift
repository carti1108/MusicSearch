import IOSScreens
import RIBs
import RIBsUIKit
import SharedArchiveDomain
import SharedArchiveTesting
import SharedFeatureMusicRecognition
import SharedFeatureMusicRecognitionInterface
import SharedFeatureMusicRecognitionTesting
import SharedPresentationTesting
import SharedSearchDomain
import SharedSearchTesting
import SharedTimeInfrastructure
import UIKit

@MainActor
func makeExampleRootViewController() -> UIViewController {
    MusicRecognitionExample().makeRoot()
}

/// 음악 인식 화면만 띄운다(SRC-013). 마이크를 쓰지 않고 가짜 인식기로 상황을 만든다. 고르기는 이벤트 기록으로 보인다.
@MainActor
final class MusicRecognitionExample: MusicRecognitionListener {
    private let parent = TestParentRouter()
    private let recognizer = FakeMusicRecognizer()
    private let searchCatalog = StubSearchCatalogUseCase()
    private lazy var builder = MusicRecognitionBuilder(
        dependency: FakeMusicRecognitionDependency(
            musicRecognizer: recognizer,
            searchCatalogUseCase: searchCatalog,
            fetchArchiveRecordIndexUseCase: FetchArchiveRecordIndexUseCaseImpl(repository: InMemoryArchiveRepository()),
            sleeper: TaskSleeper()
        ),
        viewFactory: IOSViewFactory()
    )
    private var recognition: (any ViewableRouting)?
    private weak var navigation: UINavigationController?
    private weak var menu: ExampleMenuViewController?

    func makeRoot() -> UIViewController {
        let menu = ExampleMenuViewController(title: "음악 인식", items: [
            .init(title: "계속 듣는 중 · 15초 뒤 못 찾음") { self.open(nil) },
            .init(title: "곡을 찾음") { self.open(.success(.mock)) },
            .init(title: "곡은 찾았지만 검색 0건") { self.open(.success(.mock), catalog: .success(CatalogSearchResult())) },
            .init(title: "못 찾음") { self.open(.failure(.notFound)) },
            .init(title: "마이크 권한 거부") { self.open(.failure(.microphonePermissionDenied)) },
            .init(title: "인식 네트워크 실패") { self.open(.failure(.networkFailed)) },
            .init(title: "검색 네트워크 실패") { self.open(.success(.mock), catalog: .failure(.unavailable)) },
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
        menu?.log("새 기록 열기 · \(track.title) · \(track.albumTitle ?? "앨범 없음")")
    }

    func didSelectExistingRecord(_ item: ArchiveItem) {
        menu?.log("기존 기록 열기 · \(item.title)")
    }

    func didCloseMusicRecognition() {
        guard let recognition else { return }
        self.recognition = nil
        parent.detach(recognition)
        navigation?.popViewController(animated: true)
        menu?.log("뒤로")
    }

    private func open(
        _ result: Result<RecognizedTrack, MusicRecognizerError>?,
        catalog: Result<CatalogSearchResult, MusicCatalogError> = .success(.mock)
    ) {
        guard recognition == nil, let navigation else { return }
        recognizer.result = result
        searchCatalog.result = catalog
        let router = builder.build(listener: self)
        parent.attach(router)
        navigation.pushViewController(router.viewControllable.uiviewController, animated: true)
        recognition = router
    }
}
