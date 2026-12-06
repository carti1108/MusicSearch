import RIBs
import SharedArchiveDomain
import SharedFeatureArchiveFolderInterface

final class ArchiveFolderInteractor: PresentableInteractor<any ArchiveFolderViewContract> {
    private let fetchSmartFoldersUseCase: any FetchSmartFoldersUseCase
    private weak var listener: (any ArchiveFolderListener)?
    private var viewState = ArchiveFolderViewState()

    init(
        presenter: any ArchiveFolderViewContract,
        fetchSmartFoldersUseCase: any FetchSmartFoldersUseCase,
        listener: any ArchiveFolderListener
    ) {
        self.fetchSmartFoldersUseCase = fetchSmartFoldersUseCase
        self.listener = listener
        super.init(presenter: presenter)
    }

    override func didBecomeActive() {
        presenter.onAction = { [weak self] in self?.handle($0) }
    }

    override func willResignActive() {
        presenter.onAction = nil
    }

    func refresh() { load() }

    private func handle(_ action: ArchiveFolderViewAction) {
        switch action {
        case .appeared:
            load()
        case .folderTapped(let type):
            guard let folder = viewState.folders.flatMap({ Self.folder(type, in: $0) }) else { return }
            listener?.didSelectFolder(folder)
        case .closeTapped:
            listener?.didCloseFolders()
        }
    }

    private func load() {
        _ = try? task { [weak self] in
            guard let self else { return }
            // 실패하면 보이던 폴더를 그대로 둔다. 다음에 화면이 보일 때 다시 불러온다.
            guard let folders = try? await fetchSmartFoldersUseCase.execute() else { return }
            let next = ArchiveFolderViewState(folders: folders)
            guard next != viewState else { return }
            viewState = next
            presenter.render(next)
        }
    }

    private static func folder(_ type: FolderType, in folders: SmartFolders) -> FolderItem? {
        (folders.releaseYear + folders.listenYear + folders.genre + folders.rating).first { $0.type == type }
    }
}
