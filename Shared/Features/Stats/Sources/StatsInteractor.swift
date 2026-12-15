import RIBs
import SharedArchiveDomain
import SharedFeatureStatsInterface

/// 많이 들은 아티스트 통계(ARC-024). 탭이 보일 때와 기록이 바뀌었을 때 다시 센다.
final class StatsInteractor: PresentableInteractor<any StatsViewContract> {
    static let noTopGenre = "없음"

    private let fetchArtistStatsUseCase: any FetchArtistStatsUseCase
    private weak var listener: (any StatsListener)?
    private var stats: ArtistStats?
    private var viewState = StatsViewState.loading

    init(presenter: any StatsViewContract, dependency: any StatsDependency, listener: any StatsListener) {
        fetchArtistStatsUseCase = dependency.fetchArtistStatsUseCase
        self.listener = listener
        super.init(presenter: presenter)
        presenter.render(viewState)
    }

    override func didBecomeActive() {
        presenter.onAction = { [weak self] in self?.handle($0) }
    }

    override func willResignActive() {
        presenter.onAction = nil
    }

    func refresh() { load() }

    private func handle(_ action: StatsViewAction) {
        switch action {
        case .appeared:
            load()
        case .artistTapped(let key):
            guard let artist = stats?.artists.first(where: { $0.key == key }) else { return }
            listener?.didSelectArtistFolder(FolderItem(title: artist.displayName, subtitle: "\(artist.count) 곡", type: .artist(key: key)))
        case .goToArchiveTapped:
            listener?.didTapGoToArchive()
        }
    }

    private func load() {
        _ = try? task { [weak self] in
            guard let self else { return }
            // 실패하면 보이던 화면을 그대로 둔다. 다음에 탭이 보일 때 다시 센다.
            guard let stats = try? await fetchArtistStatsUseCase.execute() else { return }
            self.stats = stats
            render(Self.viewState(for: stats))
        }
    }

    private func render(_ next: StatsViewState) {
        guard next != viewState else { return }
        viewState = next
        presenter.render(next)
    }

    private static func viewState(for stats: ArtistStats) -> StatsViewState {
        guard !stats.artists.isEmpty else { return .empty }
        return .ranked(StatsSummary(
            totalCount: stats.totalCount,
            artistCount: stats.artistCount,
            topGenreName: stats.topGenreID ?? noTopGenre,
            artists: stats.artists
        ))
    }
}
