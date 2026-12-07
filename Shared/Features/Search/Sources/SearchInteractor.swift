import RIBs
import SharedCommonDomain
import SharedFeatureSearchInterface
import SharedSearchDomain

final class SearchInteractor: PresentableInteractor<any SearchViewContract> {
    /// 외부 곡·앨범 검색 디바운스(ARC-010).
    static let debounce: Duration = .milliseconds(500)
    /// 0건일 때와 호출이 실패했을 때 같은 문구를 쓴다(ARC-010).
    static let emptyNotice = "검색 결과가 없습니다."

    private let searchCatalogUseCase: any SearchCatalogUseCase
    private let sleeper: any Sleeper
    private weak var listener: (any SearchListener)?
    private var viewState = SearchViewState()
    private var searchTask: Task<Void, Never>?

    init(
        presenter: any SearchViewContract,
        searchCatalogUseCase: any SearchCatalogUseCase,
        sleeper: any Sleeper,
        listener: any SearchListener
    ) {
        self.searchCatalogUseCase = searchCatalogUseCase
        self.sleeper = sleeper
        self.listener = listener
        super.init(presenter: presenter)
    }

    override func didBecomeActive() {
        presenter.onAction = { [weak self] in self?.handle($0) }
    }

    override func willResignActive() {
        presenter.onAction = nil
        searchTask?.cancel()
        searchTask = nil
        update { $0.isLoading = false }
    }

    private func handle(_ action: SearchViewAction) {
        switch action {
        case .queryChanged(let query):
            queryChanged(to: query)
        case .trackTapped(let id):
            guard let track = viewState.tracks.first(where: { $0.id == id }) else { return }
            listener?.didSelectTrack(track)
        case .albumTapped(let id):
            guard let album = viewState.albums.first(where: { $0.id == id }) else { return }
            listener?.didSelectAlbum(album)
        case .manualEntryTapped:
            listener?.didRequestManualEntry()
        case .closeTapped:
            listener?.didCloseSearch()
        }
    }

    private func queryChanged(to query: String) {
        guard query != viewState.query else { return }
        searchTask?.cancel()
        searchTask = nil
        guard query.contains(where: { !$0.isWhitespace }) else {
            viewState = SearchViewState(query: query)
            presenter.render(viewState)
            return
        }
        update { $0.query = query }
        searchTask = try? task { [weak self] in await self?.search(query) }
    }

    private func search(_ query: String) async {
        do {
            try await sleeper.sleep(for: Self.debounce)
        } catch {
            return
        }
        update {
            $0.isLoading = true
            $0.notice = nil
        }
        do throws(MusicCatalogError) {
            let result = try await searchCatalogUseCase.execute(query: query)
            guard !Task.isCancelled else { return }
            update {
                $0.isLoading = false
                $0.tracks = result.tracks
                $0.albums = result.albums
                $0.notice = result.isEmpty ? Self.emptyNotice : nil
            }
        } catch {
            guard !Task.isCancelled else { return }
            update {
                $0.isLoading = false
                $0.tracks = []
                $0.albums = []
                $0.notice = error == .cancelled ? nil : Self.emptyNotice
            }
        }
    }

    private func update(_ change: (inout SearchViewState) -> Void) {
        var next = viewState
        change(&next)
        guard next != viewState else { return }
        viewState = next
        presenter.render(next)
    }
}
