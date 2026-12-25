import RIBs
import SharedArchiveDomain
import SharedFeatureGenreMapInterface
import SharedGenreMapDomain

/// 2D 장르 맵: 내 영역과 인접 미개척만 그리고, 세부장르 시트를 띄운다(MAP-001).
final class GenreMapInteractor: PresentableInteractor<any GenreMapViewContract> {
    private let fetchGenreMapSnapshotUseCase: any FetchGenreMapSnapshotUseCase
    private weak var listener: (any GenreMapListener)?
    private var viewState = GenreMapViewState()
    private var snapshot: GenreMapSnapshot?
    private var selectedGenreID: String?

    init(
        presenter: any GenreMapViewContract,
        fetchGenreMapSnapshotUseCase: any FetchGenreMapSnapshotUseCase,
        listener: any GenreMapListener
    ) {
        self.fetchGenreMapSnapshotUseCase = fetchGenreMapSnapshotUseCase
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

    // MARK: - 화면 동작

    private func handle(_ action: GenreMapViewAction) {
        switch action {
        case .appeared:
            presenter.render(viewState)
            load()
        case .retryTapped:
            load()
        case .genreTapped(let id):
            selectedGenreID = id
            applySnapshot()
        case .sheetDismissed:
            dismissSheet()
        case .archiveItemTapped(let id):
            guard case .mine(let sheet) = viewState.sheet, let item = sheet.items.first(where: { $0.id == id }) else { return }
            listener?.didRequestEditArchiveItem(item)
        case .digTapped:
            guard let sheet = viewState.sheet else { return }
            listener?.didRequestDigging(inGenre: sheet.displayName)
        }
    }

    func dismissSheet() {
        selectedGenreID = nil
        applySnapshot()
    }

    // MARK: - 불러오기

    private func load() {
        update {
            $0.isLoading = true
            $0.errorMessage = nil
        }
        _ = try? task { [weak self] in
            guard let self else { return }
            do {
                snapshot = try await fetchGenreMapSnapshotUseCase.execute()
                update { $0.isLoading = false }
                applySnapshot()
            } catch {
                update {
                    $0.isLoading = false
                    $0.errorMessage = GenreMapViewState.loadFailedMessage
                }
            }
        }
    }

    /// 그릴 장르와 선택에 맞춰 노드와 시트를 다시 그린다. 지도에서 사라진 장르의 시트는 닫는다.
    private func applySnapshot() {
        guard let snapshot else { return }
        let tiers = snapshot.tiers
        if let id = selectedGenreID, !tiers.genres.contains(where: { $0.node.id == id }) {
            selectedGenreID = nil
        }
        let sheet = selectedGenreID.flatMap { GenreMapSheet.make(genreID: $0, snapshot: snapshot) }
        update {
            $0.genres = tiers.genres
            $0.categoryCenters = tiers.categoryCenters
            $0.connections = tiers.connections
            $0.guide = snapshot.tiers.isArchiveEmpty ? GenreMapViewState.emptyArchiveGuide : nil
            $0.sheet = sheet
            $0.focusGenreID = snapshot.focusGenreID
        }
    }

    private func update(_ change: (inout GenreMapViewState) -> Void) {
        var next = viewState
        change(&next)
        guard next != viewState else { return }
        viewState = next
        presenter.render(next)
    }
}
