import RIBs
import SharedArchiveDomain
import SharedCommonDomain
import SharedSearchDomain
import SharedCrateDomain
import SharedFeatureGenreCrateInterface

/// 세부장르 크레이트 목록, 하트로 바로 아카이브, 30초 미리듣기(MAP-002, COM-009).
final class GenreCrateInteractor: PresentableInteractor<any GenreCrateViewContract> {
    private let genre: CrateGenre
    private let recordedTracks: Set<RecordedTrack>
    private let fetchGenreCrateUseCase: any FetchGenreCrateUseCase
    private let saveArchiveItemUseCase: any SaveArchiveItemUseCase
    private let deleteArchiveItemUseCase: any DeleteArchiveItemUseCase
    private let fetchArchiveRecordIndexUseCase: any FetchArchiveRecordIndexUseCase
    private let archiveCalendar: any ArchiveCalendar
    private let preview: GenreCratePreview
    private weak var listener: (any GenreCrateListener)?
    private var viewState: GenreCrateViewState
    private var hasLoaded = false
    /// 이 화면에서 하트로 저장한 곡 ID → 저장된 기록 ID. 다시 누르면 이 기록을 지운다.
    private var savedItemIDs: [String: ArchiveItemID] = [:]
    /// 열기 전부터 아카이브에 있던 곡 ID → 그 기록. 하트를 누르면 이 기록을 연다(ARC-003-D).
    private var existingItems: [String: ArchiveItem] = [:]
    /// 저장·삭제가 끝나지 않은 곡. 연달아 누른 탭은 무시한다.
    private var pendingTrackIDs: Set<String> = []
    /// 지금 미리듣기 작업. 새로 재생하거나 멈추면 취소한다.
    private var playback: Task<Void, Never>?
    /// 늦게 끝난 주소 찾기가 이후 요청을 덮지 않도록 요청마다 올린다.
    private var playRequest = 0
    private var unavailableSequence = 0

    init(
        presenter: any GenreCrateViewContract,
        genre: CrateGenre,
        recordedTracks: Set<RecordedTrack>,
        fetchGenreCrateUseCase: any FetchGenreCrateUseCase,
        saveArchiveItemUseCase: any SaveArchiveItemUseCase,
        deleteArchiveItemUseCase: any DeleteArchiveItemUseCase,
        fetchArchiveRecordIndexUseCase: any FetchArchiveRecordIndexUseCase,
        archiveCalendar: any ArchiveCalendar,
        preview: GenreCratePreview,
        listener: any GenreCrateListener
    ) {
        self.genre = genre
        self.recordedTracks = recordedTracks
        self.fetchGenreCrateUseCase = fetchGenreCrateUseCase
        self.saveArchiveItemUseCase = saveArchiveItemUseCase
        self.deleteArchiveItemUseCase = deleteArchiveItemUseCase
        self.fetchArchiveRecordIndexUseCase = fetchArchiveRecordIndexUseCase
        self.archiveCalendar = archiveCalendar
        self.preview = preview
        self.listener = listener
        viewState = GenreCrateViewState(genreName: genre.displayName)
        super.init(presenter: presenter)
    }

    override func didBecomeActive() {
        presenter.onAction = { [weak self] in self?.handle($0) }
    }

    /// 화면을 벗어나면 미리듣기를 멈춘다(MAP-002).
    override func willResignActive() {
        stopPreview()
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
            stopPreview()
            listener?.didCloseGenreCrate()
        case .likeTapped(let id):
            toggleLike(trackID: id)
        case .playTapped(let id):
            if viewState.playingTrackID == id { stopPreview() } else { startPreview(trackID: id) }
        case .centeredTrackChanged(let id):
            // 재생 중일 때만 도착한 곡을 이어 재생한다(MAP-002).
            guard let playing = viewState.playingTrackID, playing != id else { return }
            startPreview(trackID: id)
        }
    }

    // MARK: - 30초 미리듣기

    /// 그 곡만 재생한다. 재생기가 이전 재생을 멈춘다(COM-009-E).
    private func startPreview(trackID: String) {
        guard let track = viewState.tracks.first(where: { $0.id == trackID }) else { return }
        playRequest += 1
        let request = playRequest
        playback?.cancel()
        playback = try? task { [weak self] in
            guard let self else { return }
            guard let url = await preview.url(for: track) else {
                if request == playRequest { previewUnavailable(trackID: trackID) }
                return
            }
            guard request == playRequest, !Task.isCancelled else { return }
            update {
                $0.playingTrackID = trackID
                $0.previewElapsed = 0
            }
            for await event in preview.play(url: url, track: track) {
                guard request == playRequest else { return }
                if handle(event, trackID: trackID) { return }
            }
        }
    }

    /// 재생이 끝났으면 true.
    private func handle(_ event: AudioPreviewEvent, trackID: String) -> Bool {
        switch event {
        case .progress(let seconds):
            update { $0.previewElapsed = min(seconds, GenreCrateViewState.previewDuration) }
            return false
        case .finished, .interrupted:
            resetPlayback()
            return true
        case .failed:
            previewUnavailable(trackID: trackID)
            return true
        }
    }

    private func stopPreview() {
        playRequest += 1
        playback?.cancel()
        playback = nil
        if viewState.playingTrackID != nil { preview.stop() }
        resetPlayback()
    }

    /// 주소가 없거나 재생이 끊긴 곡(COM-009-F). 다른 곡이 재생 중이었으면 멈춘다.
    private func previewUnavailable(trackID: String) {
        if viewState.playingTrackID != nil, viewState.playingTrackID != trackID { preview.stop() }
        unavailableSequence += 1
        let notice = PreviewUnavailableNotice(trackID: trackID, sequence: unavailableSequence)
        update {
            $0.playingTrackID = nil
            $0.previewElapsed = 0
            $0.previewUnavailable = notice
        }
    }

    private func resetPlayback() {
        update {
            $0.playingTrackID = nil
            $0.previewElapsed = 0
        }
    }

    private func toggleLike(trackID: String) {
        guard !pendingTrackIDs.contains(trackID),
              let track = viewState.tracks.first(where: { $0.id == trackID }) else { return }
        if let existing = existingItems[trackID] {
            listener?.didRequestOpenArchiveItem(existing)
            return
        }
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
        let item: ArchiveItem
        do {
            item = try await saveArchiveItemUseCase.execute(draft(for: track))
        } catch ArchiveSaveError.duplicate(let existing) {
            markExisting([track.id: existing])
            listener?.didRequestOpenArchiveItem(existing)
            return
        } catch {
            return
        }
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

    /// 색인을 못 읽으면 빈 하트로 둔다. 하트를 누르면 저장 단계에서 다시 가린다(ARC-003-C).
    private func loadExistingItems(of tracks: [CrateTrack]) async {
        guard let index = try? await fetchArchiveRecordIndexUseCase.execute() else { return }
        var found: [String: ArchiveItem] = [:]
        for track in tracks {
            found[track.id] = index.existing(ArchiveRecordKey(kind: .track, title: track.title, artist: track.artist))
        }
        markExisting(found)
    }

    private func markExisting(_ items: [String: ArchiveItem]) {
        existingItems.merge(items) { _, new in new }
        update { $0.likedTrackIDs.formUnion(items.keys) }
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
                await loadExistingItems(of: tracks)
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
