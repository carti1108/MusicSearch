import IOSScreens
import RIBs
import RIBsUIKit
import SharedArchiveDomain
import SharedArchiveTesting
import SharedFeatureCrate
import SharedFeatureCrateInterface
import SharedFeatureCrateTesting
import SharedPresentationTesting
import SharedSearchDomain
import SharedSearchTesting
import UIKit

@MainActor
func makeExampleRootViewController() -> UIViewController {
    CrateExample().makeRoot()
}

/// 크레이트 화면만 띄운다(DIG-004). 기록·디깅으로 넘기는 일은 이벤트 기록으로 보인다.
@MainActor
final class CrateExample: CrateListener {
    private let parent = TestParentRouter()
    private var crate: (any ViewableRouting)?
    private weak var navigation: UINavigationController?
    private weak var menu: ExampleMenuViewController?

    func makeRoot() -> UIViewController {
        let menu = ExampleMenuViewController(title: "크레이트", items: [
            .init(title: "담은 곡 · 하나는 기록됨") { self.open(CrateExampleData.items) },
            .init(title: "비어 있음") { self.open([]) },
        ])
        let navigation = UINavigationController(rootViewController: menu)
        // 실제 셸(RootViewController)과 같이 시스템 내비게이션 바와 뒤로 가기 제스처를 쓰지 않는다.
        navigation.setNavigationBarHidden(true, animated: false)
        navigation.interactivePopGestureRecognizer?.isEnabled = false
        self.menu = menu
        self.navigation = navigation
        return navigation
    }

    func didRequestDigging(from item: CrateItem) { close(log: "여기서 디깅 · \(item.track.title)") }
    func didRequestRecording(_ item: CrateItem) { close(log: "기록하기 · \(item.track.title)") }
    func didChangeCrate() { menu?.log("크레이트에서 빼기") }
    func didCloseCrate() { close(log: "뒤로") }

    private func open(_ items: [CrateItem]) {
        guard crate == nil, let navigation else { return }
        let repository = InMemoryCrateRepository(items: items)
        let builder = CrateBuilder(
            dependency: FakeCrateDependency(
                fetchCrateUseCase: FetchCrateUseCaseImpl(
                    crateRepository: repository, archiveRepository: InMemoryArchiveRepository(items: [CrateExampleData.record])
                ),
                removeCrateItemUseCase: RemoveCrateItemUseCaseImpl(repository: repository),
                findPreviewURLUseCase: FindPreviewURLUseCaseImpl(catalog: FakeMusicCatalog()),
                audioPreviewPlayer: FakeAudioPreviewPlayer()
            ),
            viewFactory: IOSViewFactory()
        )
        let router = builder.build(listener: self)
        parent.attach(router)
        navigation.pushViewController(router.viewControllable.uiviewController, animated: true)
        crate = router
    }

    private func close(log message: String) {
        guard let crate else { return }
        self.crate = nil
        parent.detach(crate)
        navigation?.popViewController(animated: true)
        menu?.log(message)
    }
}

@MainActor
private enum CrateExampleData {
    static let record = makeItem(id: "recorded", title: "Sometimes", artist: "my bloody valentine")
    static let items = [
        makeCrateItem(
            id: "c1", track: CrateTrack(title: "Rutti", artist: "Slowdive", albumTitle: "Pygmalion"),
            discoveryPath: DiscoveryPath(originTitle: "Alison", originArtist: "Slowdive", clue: "이 아티스트의 다른 앨범")
        ),
        makeCrateItem(
            id: "c2", track: CrateTrack(title: "Sometimes", artist: "my bloody valentine"),
            discoveryPath: DiscoveryPath(originTitle: "Alison", originArtist: "Slowdive", clue: "샘플 원곡")
        ),
    ]
}
