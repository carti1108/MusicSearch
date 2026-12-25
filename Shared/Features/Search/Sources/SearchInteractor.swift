import RIBs
import SharedArchiveDomain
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
    private let archive: SearchArchiveActions
    private let isMusicRecognitionAvailable: Bool
    private weak var listener: (any SearchListener)?
    private var viewState = SearchViewState()
    private var searchTask: Task<Void, Never>?
    /// 이 화면에서 하트로 저장한 결과 → 저장된 기록 ID. 다시 누르면 이 기록을 지운다(ARC-003-D).
    private var heartedItemIDs: [CatalogID: ArchiveItemID] = [:]
    /// 저장·삭제가 끝나지 않은 결과. 연달아 누른 하트는 무시한다.
    private var pendingHeartIDs: Set<CatalogID> = []
    private var heartFeedbackSequence = 0

    init(
        presenter: any SearchViewContract,
        searchCatalogUseCase: any SearchCatalogUseCase,
        sleeper: any Sleeper,
        archive: SearchArchiveActions,
        isMusicRecognitionAvailable: Bool,
        listener: any SearchListener
    ) {
        self.searchCatalogUseCase = searchCatalogUseCase
        self.sleeper = sleeper
        self.archive = archive
        self.isMusicRecognitionAvailable = isMusicRecognitionAvailable
        self.listener = listener
        super.init(presenter: presenter)
    }

    override func didBecomeActive() {
        presenter.onAction = { [weak self] in self?.handle($0) }
        update { $0.canRecognizeMusic = isMusicRecognitionAvailable }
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
            if let pick = trackPick(id) { select(pick) }
        case .albumTapped(let id):
            if let pick = albumPick(id) { select(pick) }
        case .trackHeartTapped(let id):
            if let pick = trackPick(id) { toggleHeart(pick) }
        case .albumHeartTapped(let id):
            if let pick = albumPick(id) { toggleHeart(pick) }
        case .recognizeMusicTapped:
            listener?.didRequestMusicRecognition()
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
            viewState = SearchViewState(query: query, canRecognizeMusic: viewState.canRecognizeMusic)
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
            await markSavedResults()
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

    // MARK: - 아카이브(ARC-003)

    func refresh() {
        _ = try? task { [weak self] in await self?.markSavedResults() }
    }

    private func trackPick(_ id: CatalogID) -> SearchPick? {
        viewState.tracks.first { $0.id == id }.map(SearchPick.track)
    }

    private func albumPick(_ id: CatalogID) -> SearchPick? {
        viewState.albums.first { $0.id == id }.map(SearchPick.album)
    }

    /// 색인을 못 읽으면 하트를 그대로 둔다.
    private func markSavedResults() async {
        guard let index = try? await archive.fetchRecordIndex.execute(), !Task.isCancelled else { return }
        let picks = viewState.tracks.map(SearchPick.track) + viewState.albums.map(SearchPick.album)
        let saved = picks.filter { index.existing($0.recordKey) != nil }.map(\.id)
        update { $0.savedResultIDs = Set(saved) }
    }

    /// 같은 기록이 있으면 그 기록을, 없으면 미리 채운 새 기록을 연다(ARC-003-B). 색인을 못 읽으면 새 기록.
    private func select(_ pick: SearchPick) {
        _ = try? task { [weak self] in
            guard let self else { return }
            if let existing = try? await archive.fetchRecordIndex.execute().existing(pick.recordKey) {
                listener?.didSelectExistingRecord(existing)
            } else {
                openNewRecord(pick)
            }
        }
    }

    private func openNewRecord(_ pick: SearchPick) {
        switch pick {
        case .track(let track): listener?.didSelectTrack(track)
        case .album(let album): listener?.didSelectAlbum(album)
        }
    }

    private func toggleHeart(_ pick: SearchPick) {
        guard !pendingHeartIDs.contains(pick.id) else { return }
        pendingHeartIDs.insert(pick.id)
        _ = try? task { [weak self] in
            guard let self else { return }
            defer { pendingHeartIDs.remove(pick.id) }
            if let itemID = heartedItemIDs[pick.id] {
                await unheart(pick, itemID: itemID)
            } else if let existing = try? await archive.fetchRecordIndex.execute().existing(pick.recordKey) {
                openExisting(existing, for: pick)
            } else {
                await heart(pick)
            }
        }
    }

    /// 제안 장르로 바로 저장한다. 제안이 없으면 장르 필수(ARC-001) 때문에 새 기록 화면을 연다(ARC-003-D).
    /// 저장이 실패하면 하트를 그대로 둔다.
    private func heart(_ pick: SearchPick) async {
        let suggestions = (try? await archive.suggestGenres.execute(title: pick.title, artist: pick.artist)) ?? []
        guard !suggestions.isEmpty else {
            openNewRecord(pick)
            return
        }
        let draft = pick.draft(genreIDs: suggestions.map(\.id), listenDate: archive.calendar.now())
        do {
            let item = try await archive.save.execute(draft)
            heartedItemIDs[pick.id] = item.id
            update { $0.savedResultIDs.insert(pick.id) }
            notifyHeart(.saved)
            listener?.didChangeArchive()
        } catch ArchiveSaveError.duplicate(let existing) {
            openExisting(existing, for: pick)
        } catch {
            return
        }
    }

    private func unheart(_ pick: SearchPick, itemID: ArchiveItemID) async {
        guard (try? await archive.delete.execute(id: itemID)) != nil else { return }
        heartedItemIDs[pick.id] = nil
        update { $0.savedResultIDs.remove(pick.id) }
        notifyHeart(.removed)
        listener?.didChangeArchive()
    }

    private func notifyHeart(_ kind: SearchHeartFeedback.Kind) {
        heartFeedbackSequence += 1
        let feedback = SearchHeartFeedback(kind: kind, sequence: heartFeedbackSequence)
        update { $0.heartFeedback = feedback }
    }

    private func openExisting(_ existing: ArchiveItem, for pick: SearchPick) {
        update { $0.savedResultIDs.insert(pick.id) }
        listener?.didSelectExistingRecord(existing)
    }

    private func update(_ change: (inout SearchViewState) -> Void) {
        var next = viewState
        change(&next)
        guard next != viewState else { return }
        viewState = next
        presenter.render(next)
    }
}
