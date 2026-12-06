import RIBs
import SharedArchiveDomain
import SharedFeatureArchiveEditorInterface
import SharedFeatureSearchInterface
import SharedGenreMapDomain
import SharedSearchDomain

/// 기록 추가·수정(ARC-001, ARC-002, ARC-004, ARC-015, ARC-019).
final class ArchiveEditorInteractor: PresentableInteractor<any ArchiveEditorViewContract>, SearchListener {
    static let newTitle = "새 기록 추가"
    static let editTitle = "기록 수정"

    weak var router: (any ArchiveEditorRouting)?
    private let saveArchiveItemUseCase: any SaveArchiveItemUseCase
    private let suggestGenresUseCase: any SuggestGenresUseCase
    private let fetchAlbumTracksUseCase: any FetchAlbumTracksUseCase
    private let fetchGenreMapUseCase: any FetchGenreMapUseCase
    private weak var listener: (any ArchiveEditorListener)?
    private var viewState: ArchiveEditorViewState
    private var genreNames: [String: String] = [:]
    private var genreNodes: [GenreMapNode] = []

    init(
        presenter: any ArchiveEditorViewContract,
        editing: ArchiveItem?,
        dependency: any ArchiveEditorDependency,
        listener: any ArchiveEditorListener
    ) {
        saveArchiveItemUseCase = dependency.saveArchiveItemUseCase
        suggestGenresUseCase = dependency.suggestGenresUseCase
        fetchAlbumTracksUseCase = dependency.fetchAlbumTracksUseCase
        fetchGenreMapUseCase = dependency.fetchGenreMapUseCase
        self.listener = listener
        let calendar = dependency.archiveCalendar
        let draft = editing.map { ArchiveItemDraft(editing: $0, calendar: calendar) } ?? .new(listenDate: calendar.now())
        viewState = ArchiveEditorViewState(
            screenTitle: editing == nil ? Self.newTitle : Self.editTitle,
            isSearchAvailable: editing == nil,
            draft: draft,
            genres: draft.genreIDs.map { ArchiveEditorGenre(id: $0, displayName: $0) },
            isSaveEnabled: draft.canSave
        )
        super.init(presenter: presenter)
    }

    override func didBecomeActive() {
        presenter.onAction = { [weak self] in self?.handle($0) }
    }

    override func willResignActive() {
        presenter.onAction = nil
    }

    // MARK: - SearchListener

    func didSelectTrack(_ track: CatalogTrack) {
        router?.routeAwayFromSearch()
        editDraft { $0.fill(from: track) }
        update { $0.albumTrackTitles = [] }
        suggestGenres(title: track.title, artist: track.artist)
    }

    func didSelectAlbum(_ album: CatalogAlbum) {
        router?.routeAwayFromSearch()
        editDraft { $0.fill(from: album) }
        update { $0.albumTrackTitles = [] }
        suggestGenres(title: album.title, artist: album.artist)
        loadTracks(of: album)
    }

    // MARK: - 화면 동작

    private func handle(_ action: ArchiveEditorViewAction) {
        switch action {
        case .appeared:
            presenter.render(viewState)
            loadGenreMap()
        case .closeTapped: listener?.didCloseArchiveEditor()
        case .searchTapped: if viewState.isSearchAvailable { router?.routeToSearch() }
        case .searchDismissedByUser: router?.routeAwayFromSearch()
        case .titleChanged(let text): editDraft { $0.title = text }
        case .artistChanged(let text): editDraft { $0.artist = text }
        case .memoChanged(let text): editDraft { $0.memo = text }
        case .ratingChanged(let value): editDraft { $0.setRating(value) }
        case .progressionChanged(let value): editDraft { $0.progression = value }
        case .anchorChanged(let value): editDraft { $0.isAnchor = value }
        case .listenDateChanged(let value): editDraft { $0.listenDate = value }
        case .releaseDateChanged(let value): editDraft { $0.releaseDate = value }
        case .genreQueryChanged(let query): searchGenres(query)
        case .genreAdded(let id): addGenres([id])
        case .genreRemoved(let id): editDraft { $0.genreIDs.removeAll { $0 == id } }
        case .highlightToggled(let title): toggleHighlight(title)
        case .saveTapped: save()
        case .alertConfirmed: update { $0.alert = nil }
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
        let needle = query.lowercased().filter { !$0.isWhitespace }
        let selected = Set(viewState.draft.genreIDs)
        let candidates = needle.isEmpty ? [] : genreNodes
            .filter { !selected.contains($0.id) && $0.displayName.lowercased().filter { !$0.isWhitespace }.contains(needle) }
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

    /// 서버 제안을 칩에 더한다(ARC-015). 실패하면 사용자가 직접 고르게 둔다.
    private func suggestGenres(title: String, artist: String) {
        _ = try? task { [weak self] in
            guard let self, let suggestions = try? await suggestGenresUseCase.execute(title: title, artist: artist) else { return }
            for suggestion in suggestions { genreNames[suggestion.id] = suggestion.displayName }
            addGenres(suggestions.map(\.id))
        }
    }

    // MARK: - 앨범 하이라이트

    private func loadTracks(of album: CatalogAlbum) {
        _ = try? task { [weak self] in
            guard let self, let tracks = try? await fetchAlbumTracksUseCase.execute(album: album) else { return }
            update { $0.albumTrackTitles = tracks.map(\.title) }
        }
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

    // MARK: - 저장

    private func save() {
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
                let item = try await saveArchiveItemUseCase.execute(draft)
                listener?.didSaveArchiveItem(item)
            } catch {
                update {
                    $0.isSaving = false
                    $0.alert = .saveFailed
                }
            }
        }
    }

    private static func alert(for error: ArchiveDraftError) -> ArchiveEditorAlert {
        switch error {
        case .genreRequired: .genreRequired
        case .memoTooLong: .memoTooLong
        }
    }

    // MARK: - 상태

    private func editDraft(_ change: (inout ArchiveItemDraft) -> Void) {
        update { state in
            change(&state.draft)
            state.isSaveEnabled = state.draft.canSave
            state.genres = state.draft.genreIDs.map { [genreNames] id in
                ArchiveEditorGenre(id: id, displayName: genreNames[id] ?? id)
            }
        }
    }

    private func update(_ change: (inout ArchiveEditorViewState) -> Void) {
        var next = viewState
        change(&next)
        guard next != viewState else { return }
        viewState = next
        presenter.render(next)
    }
}
