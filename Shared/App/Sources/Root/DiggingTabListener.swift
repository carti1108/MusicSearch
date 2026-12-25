import SharedArchiveDomain
import SharedFeatureCrateInterface
import SharedFeatureDiggingInterface

/// 한 탭에 쌓인 디깅·크레이트 화면의 요청을 Root에 넘긴다.
/// 가장자리 쓸기로 닫히는 도중에 탭을 옮기면 닫힘이 다른 탭에서 도착하므로, 보이는 탭 대신 화면이 쌓인 탭을 함께 알린다.
final class DiggingTabListener: DiggingListener, CrateListener {
    private let tab: RootTab
    private weak var interactor: RootInteractor?

    init(tab: RootTab, interactor: RootInteractor) {
        self.tab = tab
        self.interactor = interactor
    }

    func didChangeArchive() { interactor?.didChangeArchive() }
    func didChangeCrate() { interactor?.didChangeCrate() }
    func didRequestCrate() { interactor?.didRequestCrate() }
    func didRequestDigging(from item: CrateItem) { interactor?.didRequestDigging(from: item) }
    func didRequestRecording(_ item: CrateItem) { interactor?.didRequestRecording(item) }
    func didCloseDigging() { interactor?.didCloseDiggingScreen(in: tab) }
    func didCloseCrate() { interactor?.didCloseDiggingScreen(in: tab) }
}
