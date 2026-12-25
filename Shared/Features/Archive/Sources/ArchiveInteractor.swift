import RIBs
import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureArchiveInterface

final class ArchiveInteractor: PresentableInteractor<any ArchiveViewContract> {
    /// 기록이 없을 때 최빈 장르 문구(ARC-008).

    private let fetchArchiveOverviewUseCase: any FetchArchiveOverviewUseCase
    private let deleteArchiveItemUseCase: any DeleteArchiveItemUseCase
    private let saveArchiveDisplayModeUseCase: any SaveArchiveDisplayModeUseCase
    private let fetchChecklistUseCase: any FetchChecklistUseCase
    private let fetchCrateUseCase: any FetchCrateUseCase
    private let musicAppPreference: any MusicAppPreference
    private weak var listener: (any ArchiveListener)?
    private var overview = ArchiveOverview(items: [])
    private var filter = ArchiveListFilter()
    private var displayMode: ArchiveDisplayMode
    private var checklist = Checklist(items: [])
    private var musicApp = MusicApp.spotify
    private var crateCount = 0
    /// 마지막으로 그린 상태. 처음 불러온 결과는 기본값과 같아도 그린다.
    private var viewState: ArchiveViewState?

    init(
        presenter: any ArchiveViewContract,
        fetchArchiveOverviewUseCase: any FetchArchiveOverviewUseCase,
        deleteArchiveItemUseCase: any DeleteArchiveItemUseCase,
        fetchArchiveDisplayModeUseCase: any FetchArchiveDisplayModeUseCase,
        saveArchiveDisplayModeUseCase: any SaveArchiveDisplayModeUseCase,
        fetchChecklistUseCase: any FetchChecklistUseCase,
        fetchCrateUseCase: any FetchCrateUseCase,
        musicAppPreference: any MusicAppPreference,
        listener: any ArchiveListener
    ) {
        self.fetchArchiveOverviewUseCase = fetchArchiveOverviewUseCase
        self.deleteArchiveItemUseCase = deleteArchiveItemUseCase
        self.saveArchiveDisplayModeUseCase = saveArchiveDisplayModeUseCase
        self.fetchChecklistUseCase = fetchChecklistUseCase
        self.fetchCrateUseCase = fetchCrateUseCase
        self.musicAppPreference = musicAppPreference
        displayMode = fetchArchiveDisplayModeUseCase.execute()
        self.listener = listener
        super.init(presenter: presenter)
    }

    override func didBecomeActive() {
        presenter.onAction = { [weak self] in self?.handle($0) }
    }

    override func willResignActive() {
        presenter.onAction = nil
    }

    func refresh() { reload() }

    /// 다른 조건을 지우고 그 장르 하나로 거른다.
    func applyGenreFilter(_ genreID: String) {
        filter = ArchiveListFilter(genreIDs: [genreID])
        render()
        reload()
    }

    private func handle(_ action: ArchiveViewAction) {
        switch action {
        case .appeared:
            reload()
        case .addTapped:
            listener?.didTapAdd()
        case .searchTapped:
            listener?.didTapSearch()
        case .foldersTapped:
            listener?.didTapFolders()
        case .crateTapped:
            listener?.didRequestCrate()
        case .itemTapped(let id):
            guard let item = overview.items.first(where: { $0.id == id }) else { return }
            listener?.didSelectItem(item)
        case .deleteTapped(let id):
            delete(id)
        case .filterChanged(let filter):
            self.filter = filter
            render()
        case .displayModeChanged(let mode):
            displayMode = mode
            saveArchiveDisplayModeUseCase.execute(mode)
            render()
        }
    }

    /// 설정에서 체크리스트를 바꿨을 수 있어 화면이 보일 때마다 읽는다. 지운 항목의 조건은 뺀다(ARC-022).
    private func reloadChecklist() {
        checklist = fetchChecklistUseCase.execute()
        filter = filter.keepingChecks(in: checklist)
    }

    private func reload() {
        reloadChecklist()
        // 설정에서 앱을 바꿨을 수 있어 화면이 보일 때마다 읽는다(ARC-023).
        musicApp = musicAppPreference.selectedApp
        _ = try? task { [weak self] in
            guard let self else { return }
            // 실패하면 보이던 목록을 그대로 둔다. 다음에 화면이 보일 때 다시 불러온다.
            guard let overview = try? await fetchArchiveOverviewUseCase.execute() else { return }
            self.overview = overview
            render()
        }
        reloadCrateCount()
    }

    /// 읽지 못하면 보이던 수를 그대로 둔다. 목록보다 먼저 끝나면 목록과 함께 그린다.
    private func reloadCrateCount() {
        _ = try? task { [weak self] in
            guard let self, let entries = try? await fetchCrateUseCase.execute() else { return }
            crateCount = entries.count
            if viewState != nil { render() }
        }
    }

    /// 낙관적으로 먼저 빼고, 저장소 삭제가 실패하면 다시 불러와 되돌린다(ARC-005).
    private func delete(_ id: ArchiveItemID) {
        overview = overview.removing(id: id)
        render()
        _ = try? task { [weak self] in
            guard let self else { return }
            do {
                try await deleteArchiveItemUseCase.execute(id: id)
            } catch {
                reload()
            }
        }
    }

    private func render() {
        let next = ArchiveViewState(
            items: filter.apply(to: overview.items),
            genreIDs: overview.genreIDs,
            tags: ArchiveTag.counts(in: overview.items).map(\.name),
            filter: filter,
            checklist: checklist,
            displayMode: displayMode,
            musicApp: musicApp,
            crateCount: crateCount
        )
        guard next != viewState else { return }
        viewState = next
        presenter.render(next)
    }
}
