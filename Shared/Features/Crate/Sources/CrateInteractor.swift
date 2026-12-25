import RIBs
import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureCrateInterface
import SharedPresentation
import SharedSearchDomain

/// 담아 둔 곡을 다시 듣고, 빼고, 다시 디깅하고, 기록 화면으로 넘긴다(DIG-004).
final class CrateInteractor: PresentableInteractor<any CrateViewContract> {
    private let fetchCrateUseCase: any FetchCrateUseCase
    private let removeCrateItemUseCase: any RemoveCrateItemUseCase
    private let findPreviewURLUseCase: any FindPreviewURLUseCase
    private let audioPreviewPlayer: any AudioPreviewPlayer
    private weak var listener: (any CrateListener)?
    private var viewState = CrateViewState()
    /// 빼는 중인 곡. 연달아 누른 빼기를 무시한다.
    private var removingIDs: Set<CrateItemID> = []
    private lazy var previewPlayer = TrackPreviewPlayer<CrateItemID>(
        player: audioPreviewPlayer,
        onChange: { [weak self] preview in self?.update { $0.preview = preview } },
        onUnavailable: { [weak self] in self?.update { $0.previewUnavailableCount += 1 } }
    )

    init(presenter: any CrateViewContract, dependency: any CrateDependency, listener: any CrateListener) {
        fetchCrateUseCase = dependency.fetchCrateUseCase
        removeCrateItemUseCase = dependency.removeCrateItemUseCase
        findPreviewURLUseCase = dependency.findPreviewURLUseCase
        audioPreviewPlayer = dependency.audioPreviewPlayer
        self.listener = listener
        super.init(presenter: presenter)
    }

    override func didBecomeActive() {
        presenter.onAction = { [weak self] in self?.handle($0) }
        presenter.render(viewState)
        load()
    }

    /// 화면을 닫으면 미리듣기를 멈춘다(COM-009-M).
    override func willResignActive() {
        previewPlayer.stop()
        presenter.onAction = nil
    }

    private func handle(_ action: CrateViewAction) {
        switch action {
        case .retryTapped:
            guard viewState.content == .failed else { return }
            update { $0.content = .loading }
            load()
        case .previewTapped(let id):
            togglePreview(id)
        case .recordTapped(let id):
            guard let item = item(id) else { return }
            previewPlayer.stop()
            listener?.didRequestRecording(item)
        case .digTapped(let id):
            guard let item = item(id) else { return }
            previewPlayer.stop()
            listener?.didRequestDigging(from: item)
        case .removeTapped(let id):
            remove(id)
        case .closeTapped:
            listener?.didCloseCrate()
        }
    }

    // MARK: - 목록

    func refresh() { load() }

    private func load() {
        _ = try? task { [weak self] in
            guard let self else { return }
            let entries = try? await fetchCrateUseCase.execute()
            guard !Task.isCancelled else { return }
            if let entries {
                show(entries)
            } else if entriesInView == nil {
                // 이미 보이던 목록은 다시 불러오지 못해도 그대로 둔다.
                update { $0.content = .failed }
            }
        }
    }

    private func show(_ entries: [CrateEntry]) {
        if let playing = viewState.preview.id, !entries.contains(where: { $0.id == playing }) { previewPlayer.stop() }
        update { $0.content = .loaded(entries) }
    }

    private var entriesInView: [CrateEntry]? {
        guard case .loaded(let entries) = viewState.content else { return nil }
        return entries
    }

    private func item(_ id: CrateItemID) -> CrateItem? {
        entriesInView?.first { $0.id == id }?.item
    }

    // MARK: - 빼기(DIG-004-C)

    private func remove(_ id: CrateItemID) {
        guard item(id) != nil, !removingIDs.contains(id) else { return }
        removingIDs.insert(id)
        _ = try? task { [weak self] in
            guard let self else { return }
            let isRemoved = (try? await removeCrateItemUseCase.execute(id: id)) != nil
            removingIDs.remove(id)
            guard isRemoved else {
                update { $0.removeFailureCount += 1 }
                return
            }
            show((entriesInView ?? []).filter { $0.id != id })
            listener?.didChangeCrate()
        }
    }

    // MARK: - 미리듣기(COM-009)

    private func togglePreview(_ id: CrateItemID) {
        guard let track = item(id)?.track else { return }
        let info = AudioPreviewInfo(title: track.title, artist: track.artist, artworkURL: track.artworkURL)
        previewPlayer.toggle(id, info: info) { [findPreviewURLUseCase] in
            await findPreviewURLUseCase.execute(title: track.title, artist: track.artist)
        }
    }

    func stopPreview() { previewPlayer.stop() }

    // MARK: - 상태

    private func update(_ change: (inout CrateViewState) -> Void) {
        var next = viewState
        change(&next)
        guard next != viewState else { return }
        viewState = next
        presenter.render(next)
    }
}
