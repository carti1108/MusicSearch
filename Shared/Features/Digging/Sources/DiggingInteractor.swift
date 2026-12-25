import RIBs
import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureDiggingInterface
import SharedPresentation
import SharedSearchDomain

/// 발매 연결 → 단서 고르기 → 듣고 크레이트에 담기(DIG-003, DIG-006).
/// 장르 지도에서 시작하면 앞의 두 단계 없이 세부장르의 발매를 커버로 넘긴다(MAP-002).
final class DiggingInteractor: PresentableInteractor<any DiggingViewContract> {
    private let origin: DiggingOrigin
    private let findReleaseUseCase: any FindReleaseUseCase
    private let linkReleaseUseCase: any LinkReleaseUseCase
    private let fetchArtistAlbumsUseCase: any FetchArtistAlbumsUseCase
    private let fetchReleaseTracksUseCase: any FetchAlbumTracksUseCase
    private let searchSampleSourceUseCase: any SearchSampleSourceUseCase
    private let fetchGenreReleasesUseCase: any FetchGenreReleasesUseCase
    private let fetchCrateUseCase: any FetchCrateUseCase
    private let addCrateItemUseCase: any AddCrateItemUseCase
    private let audioPreviewPlayer: any AudioPreviewPlayer
    private let shuffle: @MainActor ([CatalogAlbum]) -> [CatalogAlbum]
    private weak var listener: (any DiggingListener)?
    private var viewState: DiggingViewState
    /// 연결한 발매. 맞는 발매가 없으면 nil(DIG-006-F).
    private var releaseLink: ReleaseLink?
    /// 한 번 따라간 단서의 결과. 갈래를 오가도 다시 부르거나 다시 섞지 않는다.
    private var results: [DiggingClue: DiggingResult] = [:]
    private var crateKeys: Set<ArchiveRecordKey> = []
    /// 담는 중인 곡. 연달아 누른 담기를 무시한다. ID가 다른 같은 곡도 가리도록 기록 열쇠로 본다(DIG-004-H).
    private var addingKeys: Set<ArchiveRecordKey> = []
    private lazy var previewPlayer = TrackPreviewPlayer<CatalogID>(
        player: audioPreviewPlayer,
        onChange: { [weak self] preview in self?.update { $0.preview = preview } },
        onUnavailable: { [weak self] in self?.update { $0.previewUnavailableCount += 1 } }
    )

    init(
        presenter: any DiggingViewContract,
        origin: DiggingOrigin,
        dependency: any DiggingDependency,
        shuffle: @escaping @MainActor ([CatalogAlbum]) -> [CatalogAlbum],
        listener: any DiggingListener
    ) {
        self.origin = origin
        findReleaseUseCase = dependency.findReleaseUseCase
        linkReleaseUseCase = dependency.linkReleaseUseCase
        fetchArtistAlbumsUseCase = dependency.fetchArtistAlbumsUseCase
        fetchReleaseTracksUseCase = dependency.fetchReleaseTracksUseCase
        searchSampleSourceUseCase = dependency.searchSampleSourceUseCase
        fetchGenreReleasesUseCase = dependency.fetchGenreReleasesUseCase
        fetchCrateUseCase = dependency.fetchCrateUseCase
        addCrateItemUseCase = dependency.addCrateItemUseCase
        audioPreviewPlayer = dependency.audioPreviewPlayer
        self.shuffle = shuffle
        self.listener = listener
        releaseLink = origin.releaseLink
        viewState = DiggingViewState(
            originTitle: origin.title,
            originArtist: origin.artist,
            content: Self.startContent(origin)
        )
        super.init(presenter: presenter)
    }

    private static func startContent(_ origin: DiggingOrigin) -> DiggingContent {
        if let clue = origin.presetClue { return .clues(selected: clue, result: .loading) }
        return origin.releaseLink == nil ? .linking : .clues(selected: nil, result: nil)
    }

    override func didBecomeActive() {
        presenter.onAction = { [weak self] in self?.handle($0) }
        presenter.render(viewState)
        refresh()
        if let clue = origin.presetClue {
            load(clue)
        } else if releaseLink == nil {
            findRelease()
        }
    }

    /// 화면을 닫으면 미리듣기를 멈춘다(COM-009-M).
    override func willResignActive() {
        previewPlayer.stop()
        presenter.onAction = nil
    }

    private func handle(_ action: DiggingViewAction) {
        switch action {
        case .linkRetryTapped: retryFindingRelease()
        case .releaseCandidateTapped(let id): chooseRelease(id)
        case .clueTapped(let clue): select(clue)
        case .clueRetryTapped: retryClue()
        case .releaseTapped(let id): tapRelease(id)
        case .coverCentered(let id): moveCover(to: id)
        case .releaseRetryTapped(let id): retryTracks(of: id)
        case .previewTapped(let id): togglePreview(id)
        case .addToCrateTapped(let id): addToCrate(id)
        case .crateTapped:
            previewPlayer.stop()
            listener?.didRequestCrate()
        case .closeTapped:
            listener?.didCloseDigging()
        }
    }

    // MARK: - 발매 연결(DIG-006)

    private func retryFindingRelease() {
        guard case .linkFailed = viewState.content else { return }
        findRelease()
    }

    private func findRelease() {
        update { $0.content = .linking }
        _ = try? task { [weak self] in
            guard let self else { return }
            do throws(MusicCatalogError) {
                let match = try await findReleaseUseCase.execute(
                    title: origin.title, artist: origin.artist, albumTitle: origin.albumTitle
                )
                guard !Task.isCancelled else { return }
                switch match {
                case .confirmed(let release): connect(to: release)
                case .candidates(let releases): update { $0.content = .choosingRelease(releases) }
                case .notFound: update { $0.content = .clues(selected: nil, result: nil) }
                }
            } catch {
                guard !Task.isCancelled else { return }
                update { $0.content = .linkFailed(DiggingFailure(error)) }
            }
        }
    }

    private func chooseRelease(_ id: CatalogID) {
        guard case .choosingRelease(let releases) = viewState.content,
              let release = releases.first(where: { $0.id == id }) else { return }
        connect(to: release)
    }

    private func connect(to release: CatalogAlbum) {
        releaseLink = ReleaseLink(album: release)
        update { $0.content = .clues(selected: nil, result: nil) }
        saveLink()
    }

    /// 기록에서 시작했을 때만 저장한다(DIG-006-E). 저장하지 못해도 디깅은 이어 가고, 다음 디깅에서 다시 찾는다.
    private func saveLink() {
        guard case .record(let item) = origin, let releaseLink else { return }
        _ = try? task { [weak self] in
            guard let self, (try? await linkReleaseUseCase.execute(releaseLink, recordID: item.id)) != nil else { return }
            listener?.didChangeArchive()
        }
    }

    // MARK: - 단서(DIG-003-C)

    private var selectedClue: DiggingClue? {
        guard case .clues(let selected, _) = viewState.content else { return nil }
        return selected
    }

    private func select(_ clue: DiggingClue) {
        guard case .clues(let selected, _) = viewState.content, selected != clue else { return }
        previewPlayer.stop()
        updateTracks { $0.content = .clues(selected: clue, result: results[clue]) }
        if results[clue] == nil { load(clue) }
    }

    private func retryClue() {
        guard let clue = selectedClue, case .failed = results[clue] else { return }
        load(clue)
    }

    private func load(_ clue: DiggingClue) {
        switch clue {
        case .artistAlbums: loadArtistAlbums()
        case .sampleSource: loadSampleSource()
        case .genre(let name): loadGenreReleases(name)
        }
    }

    private func loadArtistAlbums() {
        guard let releaseLink else {
            setResult(.empty(.releaseNotFound), for: .artistAlbums)
            return
        }
        load(.artistAlbums) { [self] () async throws(MusicCatalogError) in
            let albums = try await fetchArtistAlbumsUseCase.execute(
                artistID: releaseLink.artistCatalogID, excluding: releaseLink.releaseCatalogID
            )
            return albums.isEmpty ? .empty(.noOtherAlbums) : .releases(shuffle(albums).map { DiggingRelease(album: $0) })
        }
    }

    private func loadSampleSource() {
        guard let source = origin.sampleSource else {
            setResult(.empty(.noSampleSource), for: .sampleSource)
            return
        }
        load(.sampleSource) { [self] () async throws(MusicCatalogError) in
            let tracks = try await searchSampleSourceUseCase.execute(source)
            return tracks.isEmpty ? .empty(.sampleSourceNotFound) : .tracks(tracks)
        }
    }

    private func loadGenreReleases(_ name: String) {
        load(.genre(name)) { [self] () async throws(MusicCatalogError) in
            let albums = try await fetchGenreReleasesUseCase.execute(genreName: name)
            return albums.isEmpty ? .empty(.noGenreReleases) : .releases(shuffle(albums).map { DiggingRelease(album: $0) })
        }
    }

    private func load(
        _ clue: DiggingClue, _ fetch: @escaping @MainActor () async throws(MusicCatalogError) -> DiggingResult
    ) {
        setResult(.loading, for: clue)
        _ = try? task { [weak self] in
            let result: DiggingResult
            do throws(MusicCatalogError) {
                result = try await fetch()
            } catch {
                result = .failed(DiggingFailure(error))
            }
            guard !Task.isCancelled else { return }
            self?.setResult(result, for: clue)
        }
    }

    private func setResult(_ result: DiggingResult, for clue: DiggingClue) {
        results[clue] = result
        guard selectedClue == clue else { return }
        updateTracks {
            $0.content = .clues(selected: clue, result: result)
            if showsCovers, $0.coverID == nil { $0.coverID = releases.first?.id }
        }
    }

    // MARK: - 수록곡

    /// 결과가 발매 목록인 단서. 출발점마다 하나다.
    private var releaseClue: DiggingClue { origin.presetClue ?? .artistAlbums }

    private var releases: [DiggingRelease] {
        guard case .releases(let releases) = results[releaseClue] else { return [] }
        return releases
    }

    private func tapRelease(_ id: CatalogID) {
        if showsCovers, id != viewState.coverID {
            moveCover(to: id)
        } else {
            toggleRelease(id)
        }
    }

    private func toggleRelease(_ id: CatalogID) {
        guard selectedClue == releaseClue, let release = releases.first(where: { $0.id == id }) else { return }
        if release.isExpanded {
            stopPreview(of: release)
            updateRelease(id) { $0.isExpanded = false }
            return
        }
        updateRelease(id) { $0.isExpanded = true }
        switch release.tracks {
        case nil, .failed: loadTracks(of: release.album)
        case .loading, .loaded: break
        }
    }

    private func retryTracks(of id: CatalogID) {
        guard let release = releases.first(where: { $0.id == id }), case .failed = release.tracks else { return }
        loadTracks(of: release.album)
    }

    private func loadTracks(of album: CatalogAlbum) {
        updateRelease(album.id) { $0.tracks = .loading }
        _ = try? task { [weak self] in
            guard let self else { return }
            let tracks: DiggingReleaseTracks
            do throws(MusicCatalogError) {
                tracks = .loaded(try await fetchReleaseTracksUseCase.execute(album: album))
            } catch {
                tracks = .failed(DiggingFailure(error))
            }
            guard !Task.isCancelled else { return }
            updateRelease(album.id) { $0.tracks = tracks }
        }
    }

    private func updateRelease(_ id: CatalogID, _ change: (inout DiggingRelease) -> Void) {
        let updated = releases.map { release in
            guard release.id == id else { return release }
            var next = release
            change(&next)
            return next
        }
        setResult(.releases(updated), for: releaseClue)
    }

    // MARK: - 커버 넘기기(MAP-002)

    /// 발매를 목록 대신 커버로 한 장씩 보인다. 가운데 커버의 정보만 보인다.
    private var showsCovers: Bool { origin.presetClue != nil }

    /// 들춘 수록곡이 화면에서 사라지므로 재생을 멈춘다(COM-009-M).
    private func moveCover(to id: CatalogID) {
        guard showsCovers, viewState.coverID != id, releases.contains(where: { $0.id == id }) else { return }
        previewPlayer.stop()
        updateTracks { $0.coverID = id }
    }

    // MARK: - 미리듣기(COM-009)

    private func togglePreview(_ id: CatalogID) {
        guard let track = visibleTracks(in: viewState).first(where: { $0.track.id == id })?.track else { return }
        let info = AudioPreviewInfo(title: track.title, artist: track.artist, artworkURL: track.artworkURL)
        previewPlayer.toggle(id, info: info) { track.previewURL }
    }

    func stopPreview() { previewPlayer.stop() }

    /// 접은 발매의 곡은 정지 버튼도 사라지므로 재생을 멈춘다.
    private func stopPreview(of release: DiggingRelease) {
        guard case .loaded(let tracks) = release.tracks, tracks.contains(where: { $0.id == viewState.preview.id }) else { return }
        previewPlayer.stop()
    }

    // MARK: - 크레이트(DIG-004)

    /// 읽지 못하면 표시를 그대로 둔다. 담을 때 유스케이스가 같은 곡을 다시 가린다(DIG-004-H).
    func refresh() {
        _ = try? task { [weak self] in
            guard let self, let entries = try? await fetchCrateUseCase.execute(), !Task.isCancelled else { return }
            crateKeys = Set(entries.map { ArchiveRecordKey(track: $0.item.track) })
            updateTracks { _ in }
        }
    }

    private func addToCrate(_ id: CatalogID) {
        guard let clue = selectedClue,
              let track = visibleTracks(in: viewState).first(where: { $0.track.id == id })?.crateTrack else { return }
        let key = ArchiveRecordKey(track: track)
        guard !crateKeys.contains(key), !addingKeys.contains(key) else { return }
        addingKeys.insert(key)
        updateTracks { _ in }
        _ = try? task { [weak self] in
            guard let self else { return }
            let isAdded = (try? await addCrateItemUseCase.execute(track, discoveryPath: origin.discoveryPath(following: clue))) != nil
            addingKeys.remove(key)
            if isAdded { crateKeys.insert(key) }
            updateTracks { if !isAdded { $0.addFailureCount += 1 } }
            if isAdded { listener?.didChangeCrate() }
        }
    }

    // MARK: - 상태

    /// 화면에 펼쳐진 곡과, 그 곡을 크레이트에 담을 값.
    private func visibleTracks(in state: DiggingViewState) -> [(track: CatalogTrack, crateTrack: CrateTrack)] {
        guard case .clues(_, let result) = state.content else { return [] }
        switch result {
        case .tracks(let tracks):
            return tracks.map { ($0, CrateTrack(track: $0)) }
        case .releases(let releases):
            return releases.flatMap { release -> [(track: CatalogTrack, crateTrack: CrateTrack)] in
                guard release.isExpanded, !showsCovers || release.id == state.coverID,
                      case .loaded(let tracks) = release.tracks else { return [] }
                return tracks.map { ($0, CrateTrack(track: $0, release: release.album)) }
            }
        case .loading, .failed, .empty, nil:
            return []
        }
    }

    /// 보이는 곡이나 크레이트가 바뀔 때 담은 곡 표시도 함께 맞춘다.
    private func updateTracks(_ change: (inout DiggingViewState) -> Void) {
        update { state in
            change(&state)
            let keys = visibleTracks(in: state).map { (id: $0.track.id, key: ArchiveRecordKey(track: $0.crateTrack)) }
            state.crateTrackIDs = Set(keys.filter { crateKeys.contains($0.key) }.map(\.id))
            state.addingTrackIDs = Set(keys.filter { addingKeys.contains($0.key) }.map(\.id))
        }
    }

    private func update(_ change: (inout DiggingViewState) -> Void) {
        var next = viewState
        change(&next)
        guard next != viewState else { return }
        viewState = next
        presenter.render(next)
    }
}
