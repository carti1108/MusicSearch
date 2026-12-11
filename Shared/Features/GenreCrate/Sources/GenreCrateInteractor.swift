import RIBs
import SharedArchiveDomain
import SharedCommonDomain
import SharedCrateDomain
import SharedFeatureGenreCrateInterface

/// 세부장르 크레이트 목록과 하트로 바로 아카이브(MAP-002). 미리듣기는 오디오 모듈이 생기면 붙인다.
final class GenreCrateInteractor: PresentableInteractor<any GenreCrateViewContract> {
    private let genre: CrateGenre
    private let recordedTracks: Set<RecordedTrack>
    private let fetchGenreCrateUseCase: any FetchGenreCrateUseCase
    private let saveArchiveItemUseCase: any SaveArchiveItemUseCase
    private let deleteArchiveItemUseCase: any DeleteArchiveItemUseCase
    private let archiveCalendar: any ArchiveCalendar
    private weak var listener: (any GenreCrateListener)?
    private var viewState: GenreCrateViewState
    private var hasLoaded = false
    /// 이 화면에서 하트로 저장한 곡 ID → 저장된 기록 ID. 다시 누르면 이 기록을 지운다.
    private var savedItemIDs: [String: ArchiveItemID] = [:]
    /// 저장·삭제가 끝나지 않은 곡. 연달아 누른 탭은 무시한다.
    private var pendingTrackIDs: Set<String> = []

    init(
        presenter: any GenreCrateViewContract,
        genre: CrateGenre,
        recordedTracks: Set<RecordedTrack>,
        fetchGenreCrateUseCase: any FetchGenreCrateUseCase,
        saveArchiveItemUseCase: any SaveArchiveItemUseCase,
        deleteArchiveItemUseCase: any DeleteArchiveItemUseCase,
        archiveCalendar: any ArchiveCalendar,
        listener: any GenreCrateListener
    ) {
        self.genre = genre
        self.recordedTracks = recordedTracks
        self.fetchGenreCrateUseCase = fetchGenreCrateUseCase
        self.saveArchiveItemUseCase = saveArchiveItemUseCase
        self.deleteArchiveItemUseCase = deleteArchiveItemUseCase
        self.archiveCalendar = archiveCalendar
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
        case .likeTapped(let id):
            toggleLike(trackID: id)
        }
    }

    private func toggleLike(trackID: String) {
        guard !pendingTrackIDs.contains(trackID),
              let track = viewState.tracks.first(where: { $0.id == trackID }) else { return }
        pendingTrackIDs.insert(trackID)
        let savedID = savedItemIDs[trackID]
        _ = try? task { [weak self] in
            guard let self else { return }
            defer { pendingTrackIDs.remove(trackID) }
            if let savedID {
                await unlike(trackID: trackID, itemID: savedID)
            } else {
                await like(track)
            }
        }
    }

    /// 실패하면 하트를 그대로 둔다. 실패 문구는 정책에 없다.
    private func like(_ track: CrateTrack) async {
        guard let item = try? await saveArchiveItemUseCase.execute(draft(for: track)) else { return }
        savedItemIDs[track.id] = item.id
        update { $0.likedTrackIDs.insert(track.id) }
        listener?.didChangeArchive()
    }

    private func unlike(trackID: String, itemID: ArchiveItemID) async {
        guard (try? await deleteArchiveItemUseCase.execute(id: itemID)) != nil else { return }
        savedItemIDs[trackID] = nil
        update { $0.likedTrackIDs.remove(trackID) }
        listener?.didChangeArchive()
    }

    /// 크레이트 곡과 세부장르, 나머지는 ARC-002 기본값(MAP-002).
    private func draft(for track: CrateTrack) -> ArchiveItemDraft {
        var draft = ArchiveItemDraft.new(listenDate: archiveCalendar.now())
        draft.kind = .track
        draft.title = track.title
        draft.artist = track.artist
        draft.albumTitle = track.albumTitle
        draft.artworkURL = track.imageURL
        draft.genreIDs = [genre.id]
        return draft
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
                let tracks = crate.tracks.filter { !recordedTracks.contains($0.recorded) }
                update {
                    $0.isLoading = false
                    $0.tracks = tracks
                    // 기록한 곡을 빼고 0건이면 빈 크레이트와 같다(MAP-002).
                    if tracks.isEmpty { $0.message = GenreCrateViewState.unavailableMessage }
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
