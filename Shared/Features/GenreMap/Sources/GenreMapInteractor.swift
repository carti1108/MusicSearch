import RIBs
import SharedArchiveDomain
import SharedCrateDomain
import SharedFeatureGenreCrateInterface
import SharedFeatureGenreMapInterface
import SharedGenreMapDomain

/// 2D 장르 맵의 보기 범위, 세부장르 시트, 크레이트 진입(MAP-001, MAP-002).
final class GenreMapInteractor: PresentableInteractor<any GenreMapViewContract>, GenreCrateListener {
    weak var router: (any GenreMapCrateRouting)?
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

    // MARK: - GenreCrateListener

    func didChangeArchive() {
        listener?.didChangeArchive()
    }

    func didCloseGenreCrate() {
        router?.routeAwayFromCrate()
    }

    func didRequestOpenArchiveItem(_ item: ArchiveItem) {
        listener?.didRequestEditArchiveItem(item)
    }

    // MARK: - 화면 동작

    private func handle(_ action: GenreMapViewAction) {
        switch action {
        case .appeared:
            presenter.render(viewState)
            load()
        case .retryTapped:
            load()
        case .scopeChanged(let scope):
            update { $0.scope = scope }
            applySnapshot()
        case .genreTapped(let id):
            selectedGenreID = id
            applySnapshot()
        case .sheetDismissed:
            selectedGenreID = nil
            applySnapshot()
        case .archiveItemTapped(let id):
            guard case .mine(let sheet) = viewState.sheet, let item = sheet.items.first(where: { $0.id == id }) else { return }
            listener?.didRequestEditArchiveItem(item)
        case .crateTapped:
            guard let sheet = viewState.sheet else { return }
            router?.routeToCrate(genre: sheet.crateGenre, excluding: recordedTracks(for: sheet))
        case .crateDismissedByUser:
            router?.routeAwayFromCrate()
        }
    }

    /// 내 영역 크레이트만 아카이브에 곡으로 기록한 곡을 뺀다. 앨범 기록은 빼지 않는다(MAP-002).
    private func recordedTracks(for sheet: GenreMapSheet) -> Set<RecordedTrack> {
        guard case .mine = sheet, let snapshot else { return [] }
        return Set(snapshot.items.filter { $0.kind == .track }.map { RecordedTrack(title: $0.title, artist: $0.artist) })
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

    /// 보기 범위와 선택에 맞춰 노드와 시트를 다시 그린다. 범위 밖으로 숨은 장르의 시트는 닫는다.
    private func applySnapshot() {
        guard let snapshot else { return }
        let visible = snapshot.tiers.visibleGenres(in: viewState.scope)
        if let id = selectedGenreID, !visible.contains(where: { $0.node.id == id }) {
            selectedGenreID = nil
        }
        let sheet = selectedGenreID.flatMap { GenreMapSheet.make(genreID: $0, snapshot: snapshot) }
        update {
            $0.genres = visible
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
