import RIBs
import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureArchiveFolderDetailInterface

final class ArchiveFolderDetailInteractor: PresentableInteractor<any ArchiveFolderDetailViewContract> {
    /// 내보낼 플레이리스트 이름 접두어(ARC-012).
    static let playlistNamePrefix = "MusicSearch Archive - "

    private let folder: FolderItem
    private let fetchFolderContentsUseCase: any FetchFolderContentsUseCase
    private let exportPlaylistUseCase: any ExportPlaylistUseCase
    private let checkMusicAuthorizationUseCase: any CheckMusicAuthorizationUseCase
    private let authorizeMusicUseCase: any AuthorizeMusicUseCase
    private let musicAppPreference: any MusicAppPreference
    private weak var listener: (any ArchiveFolderDetailListener)?
    private var viewState: ArchiveFolderDetailViewState
    private var exportTask: Task<Void, Never>?

    init(
        presenter: any ArchiveFolderDetailViewContract,
        folder: FolderItem,
        dependency: any ArchiveFolderDetailDependency,
        listener: any ArchiveFolderDetailListener
    ) {
        self.folder = folder
        self.fetchFolderContentsUseCase = dependency.fetchFolderContentsUseCase
        self.exportPlaylistUseCase = dependency.exportPlaylistUseCase
        self.checkMusicAuthorizationUseCase = dependency.checkMusicAuthorizationUseCase
        self.authorizeMusicUseCase = dependency.authorizeMusicUseCase
        self.musicAppPreference = dependency.musicAppPreference
        self.listener = listener
        self.viewState = ArchiveFolderDetailViewState(title: folder.title)
        super.init(presenter: presenter)
    }

    override func didBecomeActive() {
        presenter.onAction = { [weak self] in self?.handle($0) }
    }

    /// 화면을 떠나면 진행 중인 내보내기를 취소한다(ARC-013).
    override func willResignActive() {
        presenter.onAction = nil
        cancelExport()
    }

    func refresh() { load() }

    private func handle(_ action: ArchiveFolderDetailViewAction) {
        switch action {
        case .appeared:
            load()
        case .folderTapped(let type):
            guard let child = viewState.folders?.first(where: { $0.type == type }) else { return }
            listener?.didSelectFolder(child)
        case .itemTapped(let id):
            guard let item = viewState.items?.first(where: { $0.id == id }) else { return }
            listener?.didSelectItem(item)
        case .closeTapped:
            cancelExport()
            listener?.didCloseFolderDetail()
        case .exportTapped:
            exportIfAuthorized()
        case .alertConfirmed:
            confirmAlert()
        case .alertCancelled:
            update { $0.alert = nil }
        }
    }

    private func load() {
        _ = try? task { [weak self] in
            guard let self else { return }
            // 실패하면 보이던 내용을 그대로 둔다. 다음에 화면이 보일 때 다시 불러온다.
            guard let contents = try? await fetchFolderContentsUseCase.execute(folder: folder.type) else { return }
            update {
                $0.folders = contents.folders
                $0.items = contents.items
                // 설정에서 바꿨을 수 있어 불러올 때마다 읽는다(SET-002).
                $0.musicApp = self.musicAppPreference.selectedApp
            }
        }
    }

    private func confirmAlert() {
        switch viewState.alert {
        case .musicAccountRequired:
            update { $0.alert = nil }
            authorizeThenExport()
        case .exportCompleted, .exportFailed:
            update {
                $0.alert = nil
                $0.export = .idle
            }
        case nil:
            return
        }
    }

    /// 계정이 없으면 연동을 권하고 내보내지 않는다(ARC-011).
    private func exportIfAuthorized() {
        guard let items = viewState.items, !items.isEmpty, exportTask == nil else { return }
        guard checkMusicAuthorizationUseCase.execute() else {
            update { $0.alert = .musicAccountRequired }
            return
        }
        let stream = exportPlaylistUseCase.execute(items: items, playlistName: Self.playlistNamePrefix + folder.title)
        exportTask = try? task { [weak self] in
            for await progress in stream {
                self?.received(progress)
            }
            self?.exportTask = nil
        }
    }

    private func authorizeThenExport() {
        _ = try? task { [weak self] in
            guard let self else { return }
            // 로그인을 취소하거나 실패하면 아무것도 하지 않는다. 사용자가 다시 내보내기를 누를 수 있다.
            guard (try? await authorizeMusicUseCase.execute()) != nil else { return }
            exportIfAuthorized()
        }
    }

    private func received(_ progress: ExportProgress) {
        guard progress.isComplete else {
            update { $0.export = .exporting(progress) }
            return
        }
        guard progress.fatalError == nil else {
            update {
                $0.export = .idle
                $0.alert = .exportFailed
            }
            return
        }
        let success = progress.successCount
        let failed = progress.failures.count
        update {
            $0.export = .completed(successCount: success, failedCount: failed)
            $0.alert = .exportCompleted(successCount: success, failedCount: failed)
        }
    }

    private func cancelExport() {
        exportTask?.cancel()
        exportTask = nil
    }

    private func update(_ change: (inout ArchiveFolderDetailViewState) -> Void) {
        var next = viewState
        change(&next)
        guard next != viewState else { return }
        viewState = next
        presenter.render(next)
    }
}
