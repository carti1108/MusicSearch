import RIBs
import SharedCommonDomain
import SharedCrateDomain
import SharedFeatureGenreCrateInterface

/// 세부장르 크레이트 목록과 아카이브 편입 요청(MAP-002). 미리듣기는 오디오 모듈이 생기면 붙인다.
final class GenreCrateInteractor: PresentableInteractor<any GenreCrateViewContract> {
    private let genre: CrateGenre
    private let fetchGenreCrateUseCase: any FetchGenreCrateUseCase
    private weak var listener: (any GenreCrateListener)?
    private var viewState: GenreCrateViewState
    private var hasLoaded = false

    init(
        presenter: any GenreCrateViewContract,
        genre: CrateGenre,
        fetchGenreCrateUseCase: any FetchGenreCrateUseCase,
        listener: any GenreCrateListener
    ) {
        self.genre = genre
        self.fetchGenreCrateUseCase = fetchGenreCrateUseCase
        self.listener = listener
        viewState = GenreCrateViewState(genreName: genre.displayName)
        super.init(presenter: presenter)
    }

    override func didBecomeActive() {
        presenter.onAction = { [weak self] in self?.handle($0) }
    }

    override func willResignActive() {
        presenter.onAction = nil
    }

    private func handle(_ action: GenreCrateViewAction) {
        switch action {
        case .appeared:
            presenter.render(viewState)
            if !hasLoaded { load() }
        case .retryTapped:
            if viewState.isRetryAvailable { load() }
        case .closeTapped:
            listener?.didCloseGenreCrate()
        case .archiveTrackTapped(let id):
            guard let track = viewState.tracks.first(where: { $0.id == id }) else { return }
            listener?.didRequestArchiveTrack(track, genre: genre)
        case .archiveAlbumTapped(let id):
            guard let album = viewState.albums.first(where: { $0.id == id }) else { return }
            listener?.didRequestArchiveAlbum(album, genre: genre)
        }
    }

    private func load() {
        hasLoaded = true
        update {
            $0.isLoading = true
            $0.message = nil
            $0.isRetryAvailable = false
        }
        _ = try? task { [weak self] in
            guard let self else { return }
            do throws(BackendError) {
                let crate = try await fetchGenreCrateUseCase.execute(genreID: genre.id)
                update {
                    $0.isLoading = false
                    $0.albums = crate.albums
                    $0.tracks = crate.tracks
                }
            } catch {
                update { Self.apply(error, to: &$0) }
            }
        }
    }

    /// 곡이 0건이면 다시 시도해도 같으므로 안내만 한다(MAP-002).
    private static func apply(_ error: BackendError, to state: inout GenreCrateViewState) {
        state.isLoading = false
        switch error {
        case .tracksUnavailable:
            state.message = GenreCrateViewState.unavailableMessage
            state.isRetryAvailable = false
        default:
            state.message = GenreCrateViewState.failedMessage
            state.isRetryAvailable = true
        }
    }

    private func update(_ change: (inout GenreCrateViewState) -> Void) {
        var next = viewState
        change(&next)
        guard next != viewState else { return }
        viewState = next
        presenter.render(next)
    }
}
