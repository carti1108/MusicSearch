import RIBs
import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureArchiveEditorInterface
import SharedGenreMapDomain
import SharedSearchDomain

/// 기록 추가·수정(ARC-001, ARC-002, ARC-004, ARC-015, ARC-019, DIG-004, DIG-007).
final class ArchiveEditorInteractor: PresentableInteractor<any ArchiveEditorViewContract> {
    static let newTitle = "새 기록 추가"
    static let editTitle = "기록 수정"

    private let start: ArchiveEditorStart
    private let saveArchiveItemUseCase: any SaveArchiveItemUseCase
    private let recordCrateItemUseCase: any RecordCrateItemUseCase
    private let suggestGenresUseCase: any SuggestGenresUseCase
    private let fetchAlbumTracksUseCase: any FetchAlbumTracksUseCase
    private let fetchGenreMapUseCase: any FetchGenreMapUseCase
    private let fetchArchiveTagsUseCase: any FetchArchiveTagsUseCase
    private let archiveCalendar: any ArchiveCalendar
    private let deleteArchiveItemUseCase: any DeleteArchiveItemUseCase
    private weak var listener: (any ArchiveEditorListener)?
    private var viewState: ArchiveEditorViewState
    /// 시트를 처음 연 상태. 미리 채운 값과 열면서 받은 장르 제안도 여기 들어간다(ARC-020).
    private var initialDraft: ArchiveItemDraft
    /// 고치고 있는 저장된 기록. 새 기록이면 nil. 디깅의 출발점이 된다(DIG-003-A).
    private var savedItem: ArchiveItem?
    private var genreNames: [String: String] = [:]
    private var genreNodes: [GenreMapNode] = []
    /// 다른 기록에 쓴 태그. 많이 쓴 순.
    private var knownTags: [String] = []
    private let previewSource: ArchiveEditorPreviewSource
    private var playback: Task<Void, Never>?
    /// 누를 때마다 늘린다. 늦게 끝난 이전 요청이 상태를 덮지 않게 한다.
    private var playRequest = 0

    init(
        presenter: any ArchiveEditorViewContract,
        start: ArchiveEditorStart,
        dependency: any ArchiveEditorDependency,
        listener: any ArchiveEditorListener
    ) {
        self.start = start
        saveArchiveItemUseCase = dependency.saveArchiveItemUseCase
        recordCrateItemUseCase = dependency.recordCrateItemUseCase
        suggestGenresUseCase = dependency.suggestGenresUseCase
        fetchAlbumTracksUseCase = dependency.fetchAlbumTracksUseCase
        fetchGenreMapUseCase = dependency.fetchGenreMapUseCase
        fetchArchiveTagsUseCase = dependency.fetchArchiveTagsUseCase
        archiveCalendar = dependency.archiveCalendar
        deleteArchiveItemUseCase = dependency.deleteArchiveItemUseCase
        previewSource = ArchiveEditorPreviewSource(
            findPreviewURLUseCase: dependency.findPreviewURLUseCase, player: dependency.audioPreviewPlayer
        )
        self.listener = listener
        let draft = ArchiveItemDraft.starting(start, calendar: dependency.archiveCalendar)
        let isEditing = draft.editingID != nil
        initialDraft = draft
        if case .edit(let item) = start { savedItem = item }
        viewState = ArchiveEditorViewState(
            screenTitle: isEditing ? Self.editTitle : Self.newTitle,
            draft: draft,
            genres: draft.genreIDs.map { ArchiveEditorGenre(id: $0, displayName: $0) },
            checklist: dependency.fetchChecklistUseCase.execute(),
            isSaveEnabled: draft.canSave,
            musicApp: dependency.musicAppPreference.selectedApp
        )
        super.init(presenter: presenter)
    }

    override func didBecomeActive() {
        presenter.onAction = { [weak self] in self?.handle($0) }
    }

    /// 시트를 닫거나 저장·삭제로 내려가면 미리듣기를 멈춘다(COM-009).
    override func willResignActive() {
        stopPreview()
        presenter.onAction = nil
    }

    // MARK: - 화면 동작

    private func handle(_ action: ArchiveEditorViewAction) {
        switch action {
        case .appeared:
            presenter.render(viewState)
            loadGenreMap()
            loadTags()
            loadFromSearch()
        case .closeTapped: close()
        case .discardConfirmed: listener?.didCloseArchiveEditor()
        case .deleteTapped:
            guard viewState.canDelete else { return }
            update { $0.isDeleteConfirming = true }
        case .deleteConfirmed: delete()
        case .deleteCancelled: update { $0.isDeleteConfirming = false }
        case .dismissConfirmationCancelled: update { $0.dismissConfirmation = nil }
        case .titleChanged(let text): editDraft { $0.title = text }
        case .artistChanged(let text): editDraft { $0.artist = text }
        case .memoChanged(let text): editDraft { $0.memo = text }
        case .ratingChanged(let value): editDraft { $0.setRating(value) }
        case .checkToggled(let id): toggleCheck(id)
        case .listenDateChanged(let value): editDraft { $0.listenDate = value }
        case .releaseDateChanged(let value): editDraft { $0.releaseDate = value }
        case .genreQueryChanged(let query): searchGenres(query)
        case .genreAdded(let id): addGenres([id])
        case .genreRemoved(let id): editDraft { $0.genreIDs.removeAll { $0 == id } }
        case .tagQueryChanged(let query): update { $0.tagQuery = query }
        case .tagSubmitted: addTag(viewState.tagQuery)
        case .tagAdded(let tag): addTag(tag)
        case .tagRemoved(let tag): editDraft { $0.tags.removeAll { $0 == tag } }
        case .highlightToggled(let title): toggleHighlight(title)
        case .releaseTypeTapped(let type): toggleReleaseType(type)
        case .sampleArtistChanged(let text): editDraft { $0.sampleArtist = text }
        case .sampleTitleChanged(let text): editDraft { $0.sampleTitle = text }
        case .saveTapped: save()
        case .alertConfirmed: confirmAlert()
        case .alertCancelled: update { $0.alert = nil }
        case .previewTapped: togglePreview()
        case .digTapped: dig()
        case .digConfirmed(let savesChanges): confirmDigging(savesChanges: savesChanges)
        }
    }

    // MARK: - 30초 미리듣기(COM-009)

    private func togglePreview() {
        guard viewState.canPreview else { return }
        if viewState.preview == .idle { startPreview() } else { stopPreview() }
    }

    private func startPreview() {
        let draft = viewState.draft
        playRequest += 1
        let request = playRequest
        update { $0.preview = .loading }
        playback = try? task { [weak self] in
            guard let self else { return }
            guard let url = await previewSource.url(for: draft) else {
                if request == playRequest { previewUnavailable() }
                return
            }
            guard request == playRequest, !Task.isCancelled else { return }
            update { $0.preview = .playing(elapsed: 0) }
            for await event in previewSource.play(url: url, draft: draft) {
                guard request == playRequest else { return }
                if handle(event) { return }
            }
        }
    }

    /// 재생이 끝났으면 true.
    private func handle(_ event: AudioPreviewEvent) -> Bool {
        switch event {
        case .progress(let seconds):
            update { $0.preview = .playing(elapsed: min(seconds, ArchiveEditorViewState.previewDuration)) }
            return false
        case .finished, .interrupted:
            update { $0.preview = .idle }
            return true
        case .failed:
            previewUnavailable()
            return true
        }
    }

    private func stopPreview() {
        playRequest += 1
        playback?.cancel()
        playback = nil
        if case .playing = viewState.preview { previewSource.stop() }
        update { $0.preview = .idle }
    }

    /// 주소가 없거나 재생이 끊긴 곡(COM-009-F).
    private func previewUnavailable() {
        update {
            $0.preview = .idle
            $0.previewUnavailableCount += 1
        }
    }

    // MARK: - 체크(ARC-022)

    /// 목록에 있는 항목만 켜고 끈다.
    private func toggleCheck(_ id: ChecklistItemID) {
        guard viewState.checklist.items.contains(where: { $0.id == id }) else { return }
        editDraft { $0.checkIDs.formSymmetricDifference([id]) }
    }

    // MARK: - 닫기(ARC-020)

    /// 저장 중에는 닫지 않는다. 바뀐 내용이 없으면 바로 닫고, 있으면 확인 창을 띄운다.
    private func close() {
        guard !viewState.isSaving else { return }
        guard viewState.hasUnsavedChanges else {
            listener?.didCloseArchiveEditor()
            return
        }
        update { $0.dismissConfirmation = ArchiveEditorDismissConfirmation(canSave: $0.isSaveEnabled) }
    }

    // MARK: - 디깅(DIG-003-A)

    /// 바뀐 내용이 있으면 저장할지 먼저 묻는다. 방금 적은 샘플 원곡도 단서가 되기 때문이다(DIG-007-D).
    private func dig() {
        guard let savedItem, !viewState.isSaving else { return }
        guard viewState.hasUnsavedChanges else {
            listener?.didRequestDigging(from: savedItem)
            return
        }
        update { $0.dismissConfirmation = ArchiveEditorDismissConfirmation(canSave: $0.isSaveEnabled, startsDigging: true) }
    }

    private func confirmDigging(savesChanges: Bool) {
        guard let savedItem else { return }
        if savesChanges {
            save(startsDigging: true)
        } else {
            update { $0.dismissConfirmation = nil }
            listener?.didRequestDigging(from: savedItem)
        }
    }

    // MARK: - 장르

    private func loadGenreMap() {
        _ = try? task { [weak self] in
            guard let self else { return }
            // 실패하면 후보 없이 둔다. 이름을 모르는 칩은 ID로 보인다.
            guard let map = try? await fetchGenreMapUseCase.execute() else { return }
            genreNodes = map.nodes
            for node in map.nodes { genreNames[node.id] = node.displayName }
            editDraft { _ in }
        }
    }

    private func searchGenres(_ query: String) {
        let candidates = GenreSearchRanking
            .candidates(for: query, in: genreNodes, excluding: Set(viewState.draft.genreIDs))
            .map { ArchiveEditorGenre(id: $0.id, displayName: $0.displayName) }
        update {
            $0.genreQuery = query
            $0.genreCandidates = candidates
        }
    }

    private func addGenres(_ ids: [String]) {
        editDraft { draft in
            for id in ids where !draft.genreIDs.contains(id) { draft.genreIDs.append(id) }
        }
        update {
            $0.genreQuery = ""
            $0.genreCandidates = []
        }
    }

    // MARK: - 태그(ARC-017-A)

    private func loadTags() {
        _ = try? task { [weak self] in
            guard let self else { return }
            // 실패하면 추천 없이 둔다. 직접 입력은 그대로 된다.
            guard let counts = try? await fetchArchiveTagsUseCase.execute() else { return }
            knownTags = counts.map(\.name)
            update { _ in }
        }
    }

    private func addTag(_ raw: String) {
        editDraft { $0.tags = ArchiveTag.adding(raw, to: $0.tags) }
        update { $0.tagQuery = "" }
    }

    /// 아직 달지 않은 태그 중 입력(`#`·공백·대소문자 무시)이 들어간 것.
    private func tagSuggestions(for state: ArchiveEditorViewState) -> [String] {
        let needle = state.tagQuery.lowercased().filter { $0 != "#" && !$0.isWhitespace }
        return knownTags.filter { tag in
            !state.draft.tags.contains { ArchiveTag.isSame($0, tag) }
                && (needle.isEmpty || tag.lowercased().contains(needle))
        }
    }

    /// 검색에서 고른 작품으로 열었으면 세부장르를 제안받고, 앨범이면 수록곡을 불러온다.
    private func loadFromSearch() {
        switch start {
        case .searchedTrack(let track):
            suggestGenres(title: track.title, artist: track.artist)
        case .searchedAlbum(let album):
            suggestGenres(title: album.title, artist: album.artist)
            loadTracks(of: album)
        case .crateItem(let item):
            suggestGenres(title: item.track.title, artist: item.track.artist)
        case .new, .edit, .prefilled:
            break
        }
    }

    /// 서버 제안을 칩에 더한다(ARC-015). 실패하면 사용자가 직접 고르게 둔다.
    /// 사용자가 아직 고치지 않았으면 제안까지 처음 상태로 본다(ARC-020: 바로 닫아도 확인을 묻지 않는다).
    private func suggestGenres(title: String, artist: String) {
        _ = try? task { [weak self] in
            guard let self, let suggestions = try? await suggestGenresUseCase.execute(title: title, artist: artist) else { return }
            for suggestion in suggestions { genreNames[suggestion.id] = suggestion.displayName }
            let isUntouched = !viewState.hasUnsavedChanges
            addGenres(suggestions.map(\.id))
            if isUntouched {
                initialDraft = viewState.draft
                update { $0.hasUnsavedChanges = false }
            }
        }
    }

    // MARK: - 앨범 하이라이트

    private func loadTracks(of album: CatalogAlbum) {
        _ = try? task { [weak self] in
            guard let self, let tracks = try? await fetchAlbumTracksUseCase.execute(album: album) else { return }
            update { $0.albumTrackTitles = tracks.map(\.title) }
        }
    }

    private func toggleReleaseType(_ type: ReleaseType) {
        guard viewState.draft.kind == .album else { return }
        editDraft { $0.releaseType = $0.releaseType == type ? nil : type }
    }

    private func toggleHighlight(_ title: String) {
        editDraft { draft in
            if draft.highlightTrackTitles.contains(title) {
                draft.highlightTrackTitles.removeAll { $0 == title }
            } else {
                draft.highlightTrackTitles.append(title)
            }
        }
    }

    // MARK: - 삭제

    /// 확인 창에서 고른 기록을 지운다. 실패하면 시트를 두고 알린다(ARC-004).
    private func delete() {
        update { $0.isDeleteConfirming = false }
        guard let id = viewState.draft.editingID else { return }
        _ = try? task { [weak self] in
            guard let self else { return }
            do {
                try await deleteArchiveItemUseCase.execute(id: id)
                listener?.didDeleteArchiveItem(id)
            } catch {
                update { $0.alert = .deleteFailed }
            }
        }
    }

    // MARK: - 저장

    /// - Parameter startsDigging: 저장한 뒤 그 기록에서 디깅을 시작한다(DIG-003-A).
    private func save(startsDigging: Bool = false) {
        update { $0.dismissConfirmation = nil }
        guard viewState.isSaveEnabled, !viewState.isSaving else { return }
        if let error = viewState.draft.validate() {
            update { $0.alert = Self.alert(for: error) }
            return
        }
        let draft = viewState.draft
        update { $0.isSaving = true }
        _ = try? task { [weak self] in
            guard let self else { return }
            do {
                let item = try await store(draft)
                // 디깅을 먼저 알린다. 저장을 먼저 알리면 이 시트만 따로 내려가, 아래에 깔린 시트를 같이 내릴 수 없다.
                if startsDigging { listener?.didRequestDigging(from: item) }
                listener?.didSaveArchiveItem(item)
            } catch ArchiveSaveError.duplicate(let existing) {
                update {
                    $0.isSaving = false
                    $0.alert = .duplicate(existing)
                }
            } catch {
                update {
                    $0.isSaving = false
                    $0.alert = .saveFailed
                }
            }
        }
    }

    /// 크레이트에서 연 새 기록은 저장하면서 크레이트에서 뺀다(DIG-004-C). 중복 안내에서 기존 기록으로 바꿨으면 그냥 고친다.
    private func store(_ draft: ArchiveItemDraft) async throws -> ArchiveItem {
        if draft.editingID == nil, case .crateItem(let item) = start {
            return try await recordCrateItemUseCase.execute(draft, crateItemID: item.id)
        }
        return try await saveArchiveItemUseCase.execute(draft)
    }

    /// 중복 안내에서 확인을 누르면 기존 기록 수정으로 바꾼다(ARC-003-C). 다른 알럿은 닫기만 한다.
    private func confirmAlert() {
        guard case .duplicate(let existing) = viewState.alert else {
            update { $0.alert = nil }
            return
        }
        let draft = ArchiveItemDraft.starting(.edit(existing), calendar: archiveCalendar)
        initialDraft = draft
        savedItem = existing
        update {
            $0.alert = nil
            $0.screenTitle = Self.editTitle
            $0.draft = draft
            $0.genres = draft.genreIDs.map { ArchiveEditorGenre(id: $0, displayName: genreNames[$0] ?? $0) }
            $0.albumTrackTitles = []
            $0.isSaveEnabled = draft.canSave
            $0.hasUnsavedChanges = false
        }
    }

    private static func alert(for error: ArchiveDraftError) -> ArchiveEditorAlert {
        switch error {
        case .genreRequired: .genreRequired
        case .memoTooLong: .memoTooLong
        case .sampleSourceTooLong: .sampleSourceTooLong
        }
    }

    // MARK: - 상태

    private func editDraft(_ change: (inout ArchiveItemDraft) -> Void) {
        update { state in
            change(&state.draft)
            state.isSaveEnabled = state.draft.canSave
            state.hasUnsavedChanges = state.draft != initialDraft
            state.genres = state.draft.genreIDs.map { [genreNames] id in
                ArchiveEditorGenre(id: id, displayName: genreNames[id] ?? id)
            }
        }
    }

    private func update(_ change: (inout ArchiveEditorViewState) -> Void) {
        var next = viewState
        change(&next)
        next.tagSuggestions = tagSuggestions(for: next)
        guard next != viewState else { return }
        viewState = next
        presenter.render(next)
    }
}
