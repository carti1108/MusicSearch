import RIBs
import SharedArchiveDomain
import SharedArchiveTesting
import SharedCommonDomain
import SharedFeatureArchiveEditor
import SharedFeatureArchiveEditorInterface
import SharedFeatureArchiveEditorTesting
import SharedGenreMapDomain
import SharedGenreMapTesting
import SharedPresentationTesting
import SharedSearchDomain
import SharedSearchTesting
import SharedTimeTesting
import Testing

private let now = Timestamp(secondsSince1970: 1_000)
private let calendar = FixedOffsetArchiveCalendar(offsetSeconds: 0, now: now)

private func node(_ id: String, _ name: String) -> GenreMapNode {
    GenreMapNode(id: id, displayName: name, categoryId: "rock", x: 0, y: 0, parentIds: [], neighborIds: [])
}

private let genreNodes = [node("shoegaze", "Shoegaze"), node("dream-pop", "Dream Pop"), node("post-rock", "Post-Rock")]

/// 실제 장르 사전처럼 알파벳순으로 둔다. 이름이 같음 → 이름이 검색어로 시작 → 낱말이 검색어로 시작 → 그 밖에 포함 순.
private let hipHopNodes = [
    node("abstract-hip-hop", "abstract hip hop"), node("east-coast-hip-hop", "east coast hip hop"),
    node("hip-hop", "hip-hop"), node("hip-hop-soul", "hip hop soul"), node("korean-hip-hop", "korean hip-hop"),
    node("trip-hop", "trip hop"), node("chiphop", "chiphop"),
]
private let hipHopRanking = ["hip-hop", "hip-hop-soul", "korean-hip-hop", "abstract-hip-hop", "east-coast-hip-hop", "chiphop"]

private let machineGunPreview = "https://p/mg.m4a"

private let alisonTrack = CatalogTrack(
    id: CatalogID(provider: "itunes", value: "101"), title: "Alison", artist: "Slowdive",
    albumTitle: "Souvlaki", artworkURL: "https://a/100.jpg", releaseDate: CivilDate(year: 1993, month: 6, day: 1)
)
private let souvlaki = CatalogAlbum(
    id: CatalogID(provider: "itunes", value: "55"), title: "Souvlaki", artist: "Slowdive",
    artworkURL: "https://a/55.jpg", releaseDate: CivilDate(year: 1993, month: 6, day: 1)
)
private let shoegazeSuggestion = GenreSuggestion(id: "shoegaze", displayName: "Shoegaze", categoryId: "rock")

private let savedItem = ArchiveItem(
    id: ArchiveItemID("a1"), kind: .track, title: "Machine Gun", artist: "Slowdive", genreIDs: ["shoegaze"],
    rating: 4, listenDate: Timestamp(secondsSince1970: 0), platformIDs: ["itunes": "101"]
)

private let crateItem = makeCrateItem(
    id: "c1",
    track: CrateTrack(
        title: "Rutti", artist: "Slowdive", albumTitle: "Pygmalion",
        platformIDs: ["itunes": "201", "itunes.release": "66", "itunes.artist": "528315"]
    ),
    discoveryPath: DiscoveryPath(originTitle: "Alison", originArtist: "Slowdive", clue: "이 아티스트의 다른 앨범")
)

/// 기록 화면(ARC-001, ARC-002, ARC-004, ARC-015, ARC-019, DIG-003-A, DIG-004-F).
@MainActor
final class ArchiveEditorInteractorTests {
    private let repository = InMemoryArchiveRepository(items: [savedItem])
    /// 크레이트에 담아 둔 곡(DIG-004).
    private let crate = InMemoryCrateRepository(items: [crateItem])
    private let suggestions = FakeGenreSuggestionRepository(suggest: .success([shoegazeSuggestion]))
    private let catalog = FakeMusicCatalog(albumTracks: .success([
        CatalogTrack(id: CatalogID(provider: "itunes", value: "101"), title: "Alison", artist: "Slowdive"),
        CatalogTrack(id: CatalogID(provider: "itunes", value: "102"), title: "Machine Gun", artist: "Slowdive"),
    ]))
    /// 미리듣기 주소를 찾는 iTunes 검색(COM-009-H).
    private var previewCatalog = FakeMusicCatalog(tracks: .success([
        CatalogTrack(id: CatalogID(provider: "itunes", value: "102"), title: "Machine Gun", artist: "Slowdive", previewURL: machineGunPreview),
    ]))
    private let player = FakeAudioPreviewPlayer()
    /// 다른 기록에 이미 쓴 태그(ARC-017-A). 저장 확인용 `repository`와 따로 둔다.
    private let tagRepository = InMemoryArchiveRepository(items: [
        makeItem(id: "t1", tags: ["#새벽", "#드라이브"]),
        makeItem(id: "t2", tags: ["#새벽"]),
    ])
    /// 내 체크리스트(ARC-022). 기본 항목에서 `1분까지`를 지우고 하나를 더한 목록.
    private let checklist = Checklist(items: [
        ChecklistItem(id: .intro, name: "인트로"),
        ChecklistItem(id: ChecklistItemID("pop"), name: "팝적인 사운드"),
    ])
    /// 설정에서 고른 음악 앱(SET-002).
    private let musicApps = StubMusicAppPreference()
    private let views = FakeArchiveEditorViewFactory()
    private let listener = FakeArchiveEditorListener()
    private let parent = TestParentRouter()
    private var router: (any ViewableRouting)?

    private var view: FakeArchiveEditorView { views.views[0] }
    private var state: ArchiveEditorViewState { view.state! }

    private func open(_ start: ArchiveEditorStart = .new, genres: [GenreMapNode] = genreNodes) async {
        let saveArchiveItem = SaveArchiveItemUseCaseImpl(
            repository: repository, idGenerator: SequentialArchiveItemIDGenerator(), calendar: calendar
        )
        let dependency = FakeArchiveEditorDependency(
            saveArchiveItemUseCase: saveArchiveItem,
            recordCrateItemUseCase: RecordCrateItemUseCaseImpl(saveArchiveItemUseCase: saveArchiveItem, crateRepository: crate),
            suggestGenresUseCase: SuggestGenresUseCaseImpl(repository: suggestions),
            fetchAlbumTracksUseCase: FetchAlbumTracksUseCaseImpl(catalog: catalog),
            fetchGenreMapUseCase: FetchGenreMapUseCaseImpl(
                repository: FakeGenreMapRepository(genreMap: .success(genres)), cache: InMemoryGenreMapCache(), bundledNodes: []
            ),
            fetchArchiveTagsUseCase: FetchArchiveTagsUseCaseImpl(repository: tagRepository),
            archiveCalendar: calendar,
            fetchChecklistUseCase: FetchChecklistUseCaseImpl(preference: StubChecklistPreference(storedChecklist: checklist)),
            musicAppPreference: musicApps,
            deleteArchiveItemUseCase: DeleteArchiveItemUseCaseImpl(repository: repository),
            findPreviewURLUseCase: FindPreviewURLUseCaseImpl(catalog: previewCatalog),
            audioPreviewPlayer: player
        )
        let router = ArchiveEditorBuilder(dependency: dependency, viewFactory: views).build(listener: listener, start: start)
        parent.attach(router)
        self.router = router
        view.onAction?(.appeared)
        await runCurrent()
    }

    private func send(_ action: ArchiveEditorViewAction) async {
        view.onAction?(action)
        await runCurrent()
    }

    private func fillValidTrack() async {
        await send(.titleChanged("Alison"))
        await send(.artistChanged("Slowdive"))
        await send(.genreAdded(id: "shoegaze"))
    }

    @Test func 새기록일때_화면이나타나면_새기록제목과기본값을그리는지() async {
        // given / when
        await open()

        // then
        #expect(state.screenTitle == "새 기록 추가")
        #expect(state.draft == ArchiveItemDraft.new(listenDate: now))
        #expect(state.isSaveEnabled == false)
    }

    @Test func 수정할항목이있을때_화면이나타나면_저장된값과장르이름을그리는지() async {
        // given / when
        await open(.edit(savedItem))

        // then
        #expect(state.screenTitle == "기록 수정")
        #expect(state.draft == ArchiveItemDraft(editing: savedItem, calendar: calendar))
        #expect(state.genres == [ArchiveEditorGenre(id: "shoegaze", displayName: "Shoegaze")])
        #expect(state.isSaveEnabled)
    }

    @Test func 크레이트에서고른앨범일때_화면이나타나면_세부장르와작품정보를미리채운새기록을그리는지() async {
        // given
        let prefill = ArchiveEditorPrefill(
            kind: .album, title: "Souvlaki", artist: "Slowdive", albumTitle: "Souvlaki",
            artworkURL: "https://a/55.jpg", genreID: "shoegaze"
        )

        // when
        await open(.prefilled(prefill))

        // then
        #expect(state.screenTitle == "새 기록 추가")
        #expect(state.draft.editingID == nil)
        #expect(state.draft.kind == .album)
        #expect(state.draft.title == "Souvlaki")
        #expect(state.draft.artist == "Slowdive")
        #expect(state.draft.albumTitle == "Souvlaki")
        #expect(state.draft.artworkURL == "https://a/55.jpg")
        #expect(state.draft.listenDate == now)
        #expect(state.genres == [ArchiveEditorGenre(id: "shoegaze", displayName: "Shoegaze")])
        #expect(state.isSaveEnabled)
    }

    @Test func 쇼게이즈를고른뒤_장르검색어를입력하면_이름에포함되고고르지않은장르만후보인지() async {
        // given
        await open()
        await send(.genreAdded(id: "shoegaze"))

        // when
        await send(.genreQueryChanged("o"))

        // then
        #expect(state.genreCandidates.map(\.id) == ["dream-pop", "post-rock"])
    }

    @Test func 힙합장르들이있을때_hiphop을띄어쓰거나붙여입력하면_hiphop장르를맨앞에두는지() async {
        // given
        await open(genres: hipHopNodes)

        // when
        await send(.genreQueryChanged("hip hop"))

        // then
        #expect(state.genreCandidates.map(\.id) == hipHopRanking)
    }

    @Test func 힙합장르들이있을때_하이픈을넣어입력하면_띄어쓴것과같은순서인지() async {
        // given
        await open(genres: hipHopNodes)

        // when
        await send(.genreQueryChanged("Hip-Hop"))

        // then
        #expect(state.genreCandidates.map(\.id) == hipHopRanking)
    }

    @Test func 검색어를입력한뒤_후보를고르면_장르칩에넣고검색어와후보를비우는지() async {
        // given
        await open()
        await send(.genreQueryChanged("dream"))

        // when
        await send(.genreAdded(id: "dream-pop"))

        // then
        #expect(state.genres == [ArchiveEditorGenre(id: "dream-pop", displayName: "Dream Pop")])
        #expect(state.draft.genreIDs == ["dream-pop"])
        #expect(state.genreQuery == "")
        #expect(state.genreCandidates == [])
    }

    @Test func 장르칩이있을때_칩을빼면_장르에서지우는지() async {
        // given
        await open(.edit(savedItem))

        // when
        await send(.genreRemoved(id: "shoegaze"))

        // then
        #expect(state.genres == [])
        #expect(state.draft.genreIDs == [])
    }

    @Test func 새기록일때_제목과아티스트를입력하면_저장버튼이켜지는지() async {
        // given
        await open()

        // when
        await send(.titleChanged("Alison"))
        await send(.artistChanged("Slowdive"))

        // then
        #expect(state.isSaveEnabled)
    }

    @Test func 새기록일때_평점을바꾸면_0점5단위로맞춰그리는지() async {
        // given
        await open()

        // when
        await send(.ratingChanged(4.3))

        // then
        #expect(state.draft.rating == 4.5)
    }

    @Test func 검색에서고른곡으로열면_곡정보와제안장르로채우는지() async {
        // given / when
        await open(.searchedTrack(alisonTrack))

        // then
        #expect(state.draft.kind == .track)
        #expect(state.draft.title == "Alison")
        #expect(state.draft.artist == "Slowdive")
        #expect(state.draft.albumTitle == "Souvlaki")
        #expect(state.draft.artworkURL == "https://a/100.jpg")
        #expect(state.draft.releaseDate == CivilDate(year: 1993, month: 6, day: 1))
        #expect(state.draft.platformIDs == ["itunes": "101"])
        #expect(state.genres == [ArchiveEditorGenre(id: "shoegaze", displayName: "Shoegaze")])
        #expect(state.isSaveEnabled)
    }

    @Test func 장르제안이실패할때_검색에서고른곡으로열면_장르칩을비워두고알럿을띄우지않는지() async {
        // given
        suggestions.suggestResult = .failure(.unreachable)

        // when
        await open(.searchedTrack(alisonTrack))

        // then
        #expect(state.genres == [])
        #expect(state.alert == nil)
        #expect(state.draft.title == "Alison")
    }

    @Test func 검색에서고른앨범으로열면_앨범으로채우고수록곡을하이라이트후보로보이는지() async {
        // given / when
        await open(.searchedAlbum(souvlaki))

        // then
        #expect(state.draft.kind == .album)
        #expect(state.draft.title == "Souvlaki")
        #expect(state.draft.platformIDs == ["itunes": "55"])
        #expect(state.albumTrackTitles == ["Alison", "Machine Gun"])
        #expect(state.genres.map(\.id) == ["shoegaze"])
    }

    @Test func 앨범을고른뒤_수록곡을누르면_하이라이트에넣는지() async {
        // given
        await open(.searchedAlbum(souvlaki))

        // when
        await send(.highlightToggled(title: "Machine Gun"))

        // then
        #expect(state.draft.highlightTrackTitles == ["Machine Gun"])
    }

    @Test func 하이라이트곡이있을때_그곡을다시누르면_하이라이트에서빼는지() async {
        // given
        await open(.searchedAlbum(souvlaki))
        await send(.highlightToggled(title: "Machine Gun"))

        // when
        await send(.highlightToggled(title: "Machine Gun"))

        // then
        #expect(state.draft.highlightTrackTitles == [])
    }

    @Test func 앨범을고른뒤_형태를누르면_그형태로정하는지() async {
        // given
        await open(.searchedAlbum(souvlaki))

        // when
        await send(.releaseTypeTapped(.ep))

        // then
        #expect(state.draft.releaseType == .ep)
    }

    @Test func 형태를고른앨범에서_같은형태를다시누르면_형태를비우는지() async {
        // given
        await open(.searchedAlbum(souvlaki))
        await send(.releaseTypeTapped(.ep))

        // when
        await send(.releaseTypeTapped(.ep))

        // then
        #expect(state.draft.releaseType == nil)
    }

    @Test func 체크리스트가있을때_화면이나타나면_체크항목을그리는지() async {
        // given / when
        await open()

        // then
        #expect(state.checklist == checklist)
    }

    @Test func 새기록에서_체크를누르면_켜지는지() async {
        // given
        await open()

        // when
        await send(.checkToggled(ChecklistItemID("pop")))

        // then
        #expect(state.draft.checkIDs == [ChecklistItemID("pop")])
        #expect(state.hasUnsavedChanges)
    }

    @Test func 켠체크를_다시누르면_꺼지는지() async {
        // given
        await open()
        await send(.checkToggled(.intro))

        // when
        await send(.checkToggled(.intro))

        // then
        #expect(state.draft.checkIDs.isEmpty)
    }

    @Test func 목록에없는체크를_누르면_켜지지않는지() async {
        // given
        await open()

        // when
        await send(.checkToggled(.untilOneMinute))

        // then
        #expect(state.draft.checkIDs.isEmpty)
    }

    @Test func 체크를켜고저장하면_체크가함께저장되는지() async {
        // given
        await open()
        await fillValidTrack()
        await send(.checkToggled(.intro))

        // when
        await send(.saveTapped)

        // then
        let saved = try? await repository.fetchItems().first { $0.title == "Alison" }
        #expect(saved?.checkIDs == [.intro])
    }

    @Test func 곡기록에서_형태를누르면_정하지않는지() async {
        // given
        await open()

        // when
        await send(.releaseTypeTapped(.single))

        // then
        #expect(state.draft.releaseType == nil)
    }

    @Test func 장르없이_저장하면_입력오류알럿을띄우고저장하지않는지() async throws {
        // given
        await open()
        await send(.titleChanged("Alison"))
        await send(.artistChanged("Slowdive"))

        // when
        await send(.saveTapped)

        // then
        #expect(state.alert == .genreRequired)
        #expect(listener.savedItems.isEmpty)
        #expect(try await repository.fetchItems() == [savedItem])
    }

    @Test func 메모가500자를넘을때_저장하면_메모알럿을띄우는지() async {
        // given
        await open()
        await fillValidTrack()
        await send(.memoChanged(String(repeating: "가", count: 501)))

        // when
        await send(.saveTapped)

        // then
        #expect(state.alert == .memoTooLong)
        #expect(listener.savedItems.isEmpty)
    }

    @Test func 입력이올바를때_저장하면_저장하고리스너에알리는지() async throws {
        // given
        await open()
        await fillValidTrack()

        // when
        await send(.saveTapped)

        // then
        let saved = try #require(listener.savedItems.first)
        #expect(saved.id == ArchiveItemID("id-1"))
        #expect(saved.title == "Alison")
        #expect(saved.genreIDs == ["shoegaze"])
        #expect(try await repository.fetchItems().map(\.id) == [ArchiveItemID("a1"), ArchiveItemID("id-1")])
    }

    @Test func 수정할항목이저장소에없을때_저장하면_저장실패알럿을띄우고저장중을푸는지() async {
        // given
        let missing = ArchiveItem(
            id: ArchiveItemID("gone"), kind: .track, title: "A", artist: "B", genreIDs: ["shoegaze"],
            rating: 3, listenDate: Timestamp(secondsSince1970: 0)
        )
        await open(.edit(missing))

        // when
        await send(.saveTapped)
        await runUntil { !state.isSaving }

        // then
        #expect(state.alert == .saveFailed)
        #expect(state.isSaving == false)
        #expect(listener.savedItems.isEmpty)
    }

    private func saveDuplicateOfSavedItem() async {
        await open()
        await send(.titleChanged("machine gun"))
        await send(.artistChanged("Slowdive"))
        await send(.genreAdded(id: "shoegaze"))
        await send(.saveTapped)
    }

    @Test func 같은기록이있는새기록일때_저장하면_중복알럿을띄우고저장하지않는지() async throws {
        // when
        await saveDuplicateOfSavedItem()

        // then
        #expect(state.alert == .duplicate(savedItem))
        #expect(state.isSaving == false)
        #expect(listener.savedItems.isEmpty)
        #expect(try await repository.fetchItems() == [savedItem])
    }

    @Test func 중복알럿이떠있을때_기존기록열기를누르면_그기록수정화면으로바뀌는지() async {
        // given
        await saveDuplicateOfSavedItem()

        // when
        await send(.alertConfirmed)

        // then
        #expect(state.alert == nil)
        #expect(state.screenTitle == "기록 수정")
        #expect(state.draft.editingID == savedItem.id)
        #expect(state.draft.rating == 4)
        #expect(state.hasUnsavedChanges == false)
    }

    @Test func 중복알럿이떠있을때_취소를누르면_입력한내용을그대로두는지() async {
        // given
        await saveDuplicateOfSavedItem()

        // when
        await send(.alertCancelled)

        // then
        #expect(state.alert == nil)
        #expect(state.draft.title == "machine gun")
        #expect(state.draft.editingID == nil)
    }

    @Test func 알럿이떠있을때_확인을누르면_알럿을지우는지() async {
        // given
        await open()
        await send(.saveTapped)

        // when
        await send(.alertConfirmed)

        // then
        #expect(state.alert == nil)
    }

    @Test func 화면이열려있을때_닫기를누르면_리스너에닫힘을알리는지() async {
        // given
        await open()

        // when
        await send(.closeTapped)

        // then
        #expect(listener.closeCount == 1)
    }

    // MARK: - 닫기 확인(ARC-020)

    @Test func 제목과아티스트를입력했을때_닫기를누르면_닫지않고저장을포함한확인창을띄우는지() async {
        // given
        await open()
        await send(.titleChanged("Alison"))
        await send(.artistChanged("Slowdive"))

        // when
        await send(.closeTapped)

        // then
        #expect(listener.closeCount == 0)
        #expect(state.dismissConfirmation == ArchiveEditorDismissConfirmation(canSave: true))
    }

    @Test func 검색에서고른곡으로열어제안장르만채워졌을때_닫기를누르면_확인없이닫히는지() async {
        // given
        await open(.searchedTrack(alisonTrack))

        // when
        await send(.closeTapped)

        // then
        #expect(state.dismissConfirmation == nil)
        #expect(listener.closeCount == 1)
    }

    @Test func 제목만입력했을때_닫기를누르면_저장없는확인창을띄우는지() async {
        // given
        await open()
        await send(.titleChanged("Alison"))

        // when
        await send(.closeTapped)

        // then
        #expect(state.dismissConfirmation == ArchiveEditorDismissConfirmation(canSave: false))
    }

    @Test func 입력을처음값으로되돌렸을때_바뀐내용이없다고보는지() async {
        // given
        await open()
        await send(.titleChanged("Alison"))

        // when
        await send(.titleChanged(""))

        // then
        #expect(state.hasUnsavedChanges == false)
    }

    @Test func 확인창이떠있을때_버리기를누르면_리스너에닫힘을알리는지() async {
        // given
        await open()
        await send(.titleChanged("Alison"))
        await send(.closeTapped)

        // when
        await send(.discardConfirmed)

        // then
        #expect(listener.closeCount == 1)
    }

    @Test func 확인창이떠있을때_계속편집을누르면_확인창만닫고입력은그대로인지() async {
        // given
        await open()
        await send(.titleChanged("Alison"))
        await send(.closeTapped)

        // when
        await send(.dismissConfirmationCancelled)

        // then
        #expect(state.dismissConfirmation == nil)
        #expect(state.draft.title == "Alison")
        #expect(listener.closeCount == 0)
    }

    @Test func 확인창이떠있을때_저장을누르면_확인창을닫고저장하는지() async throws {
        // given
        await open()
        await fillValidTrack()
        await send(.closeTapped)

        // when
        await send(.saveTapped)

        // then
        #expect(state.dismissConfirmation == nil)
        #expect(try #require(listener.savedItems.first).title == "Alison")
    }

    // MARK: - 태그(ARC-017-A)

    @Test func 열면_다른기록에쓴태그를많이쓴순으로추천하는지() async {
        // given / when
        await open()

        // then
        #expect(state.tagSuggestions == ["#새벽", "#드라이브"])
    }

    @Test func 태그를입력했을때_추가하면_정규화해달고입력을비우는지() async {
        // given
        await open()
        await send(.tagQueryChanged(" 비 오는 날!"))

        // when
        await send(.tagSubmitted)

        // then
        #expect(state.draft.tags == ["#비오는날"])
        #expect(state.tagQuery == "")
    }

    @Test func 태그를입력하면_입력이들어간추천만보이는지() async {
        // given
        await open()

        // when
        await send(.tagQueryChanged("#드"))

        // then
        #expect(state.tagSuggestions == ["#드라이브"])
    }

    @Test func 추천태그를누르면_달고추천에서빼는지() async {
        // given
        await open()

        // when
        await send(.tagAdded("#새벽"))

        // then
        #expect(state.draft.tags == ["#새벽"])
        #expect(state.tagSuggestions == ["#드라이브"])
        #expect(state.hasUnsavedChanges)
    }

    @Test func 단태그일때_빼면_기록에서빠지고추천에다시보이는지() async {
        // given
        await open()
        await send(.tagAdded("#새벽"))

        // when
        await send(.tagRemoved("#새벽"))

        // then
        #expect(state.draft.tags.isEmpty)
        #expect(state.tagSuggestions == ["#새벽", "#드라이브"])
    }

    // MARK: - 듣기(ARC-023)

    @Test func 애플뮤직을고르고아이튠즈ID가있는기록일때_화면이나타나면_곡화면링크를그리는지() async {
        // given
        musicApps.select(.appleMusic)

        // when
        await open(.edit(savedItem))

        // then
        #expect(state.musicApp == .appleMusic)
        #expect(state.listenLink == TrackLink(url: "https://music.apple.com/song/101", kind: .track))
    }

    @Test func 새기록에제목과아티스트를썼을때_고른앱ID가없으면_검색링크를그리는지() async {
        // given
        await open()

        // when
        await fillValidTrack()

        // then
        #expect(state.listenLink == TrackLink(url: "https://open.spotify.com/search/Alison%20Slowdive", kind: .search))
    }

    @Test func 제목과아티스트가비었을때_화면이나타나면_듣기링크가없는지() async {
        // given / when
        await open()

        // then
        #expect(state.listenLink == nil)
    }

    // MARK: - 삭제(ARC-004)

    @Test func 수정중일때_기록삭제를누르면_확인창을띄우는지() async {
        // given
        await open(.edit(savedItem))

        // when
        await send(.deleteTapped)

        // then
        #expect(state.canDelete)
        #expect(state.isDeleteConfirming)
    }

    @Test func 확인창이떠있을때_기록삭제를고르면_지우고리스너에알리는지() async throws {
        // given
        await open(.edit(savedItem))
        await send(.deleteTapped)

        // when
        await send(.deleteConfirmed)

        // then
        #expect(try await repository.fetchItems().isEmpty)
        #expect(listener.deletedIDs == [savedItem.id])
    }

    @Test func 확인창이떠있을때_취소를고르면_지우지않고확인창을닫는지() async throws {
        // given
        await open(.edit(savedItem))
        await send(.deleteTapped)

        // when
        await send(.deleteCancelled)

        // then
        #expect(state.isDeleteConfirming == false)
        #expect(try await repository.fetchItems() == [savedItem])
        #expect(listener.deletedIDs.isEmpty)
    }

    @Test func 새기록일때_기록삭제를누르면_아무것도하지않는지() async {
        // given
        await open()

        // when
        await send(.deleteTapped)

        // then
        #expect(state.canDelete == false)
        #expect(state.isDeleteConfirming == false)
    }

    @Test func 저장소에없는기록일때_기록삭제를고르면_삭제실패알럿을띄우고시트를두는지() async {
        // given
        let missing = makeItem(id: "missing")
        await open(.edit(missing))
        await send(.deleteTapped)

        // when
        await send(.deleteConfirmed)

        // then
        #expect(state.alert == .deleteFailed)
        #expect(state.isDeleteConfirming == false)
        #expect(listener.deletedIDs.isEmpty)
    }

    // MARK: - 30초 미리듣기(COM-009)

    @Test func 곡기록을열었을때_미리듣기를누르면_제목과아티스트로찾은주소를재생하는지() async {
        // given
        await open(.edit(savedItem))

        // when
        await send(.previewTapped)

        // then
        #expect(previewCatalog.queries == ["Machine Gun Slowdive"])
        #expect(player.playedURLs == [machineGunPreview])
        #expect(player.playedInfos == [AudioPreviewInfo(title: "Machine Gun", artist: "Slowdive", artworkURL: nil)])
        #expect(state.preview == .playing(elapsed: 0))
    }

    @Test func 재생중일때_진행이오면_지난시간을보이는지() async {
        // given
        await open(.edit(savedItem))
        await send(.previewTapped)

        // when
        player.send(.progress(seconds: 12.4))
        await runCurrent()

        // then
        #expect(state.preview == .playing(elapsed: 12.4))
    }

    @Test func 재생중일때_다시누르면_멈추고처음상태로돌아가는지() async {
        // given
        await open(.edit(savedItem))
        await send(.previewTapped)

        // when
        await send(.previewTapped)

        // then
        #expect(player.stopCount == 1)
        #expect(state.preview == .idle)
    }

    @Test func 재생중일때_끝까지듣거나끊기면_처음상태로돌아가는지() async {
        // given
        await open(.edit(savedItem))
        await send(.previewTapped)

        // when
        player.send(.finished)
        await runCurrent()

        // then
        #expect(state.preview == .idle)
    }

    @Test func 미리듣기주소가없을때_누르면_재생하지않고안내를올리는지() async {
        // given
        previewCatalog = FakeMusicCatalog(tracks: .success([]))
        await open(.edit(savedItem))

        // when
        await send(.previewTapped)
        await send(.previewTapped)

        // then
        #expect(player.playedURLs.isEmpty)
        #expect(state.preview == .idle)
        #expect(state.previewUnavailableCount == 2)
        #expect(ArchiveEditorViewState.previewUnavailableMessage == "미리듣기를 지원하지 않는 곡입니다")
    }

    @Test func 재생중일때_시트가닫히면_재생을멈추는지() async throws {
        // given
        await open(.edit(savedItem))
        await send(.previewTapped)

        // when
        parent.detach(try #require(router))

        // then
        #expect(player.stopCount == 1)
    }

    @Test func 앨범기록이거나아티스트가비었을때_미리듣기를보이지않고눌러도재생하지않는지() async {
        // given
        await open(.searchedAlbum(souvlaki))

        // when
        await send(.previewTapped)

        // then
        #expect(state.canPreview == false)
        #expect(player.playedURLs.isEmpty)
    }


    // MARK: - 샘플 원곡(DIG-007)

    @Test func 새기록에샘플원곡을적었을때_저장하면_기록에함께저장되는지() async throws {
        // given
        await open()
        await fillValidTrack()
        await send(.sampleArtistChanged("James Brown"))
        await send(.sampleTitleChanged("Funky Drummer"))

        // when
        await send(.saveTapped)

        // then
        let saved = try await repository.fetchItems().last
        #expect(saved?.title == "Alison")
        #expect(saved?.sampleSource == SampleSource(artist: "James Brown", title: "Funky Drummer"))
    }

    @Test func 샘플원곡을비워두었을때_저장하면_샘플원곡없이저장되는지() async throws {
        // given
        await open()
        await fillValidTrack()

        // when
        await send(.saveTapped)

        // then
        let saved = try await repository.fetchItems().last
        #expect(saved?.title == "Alison")
        #expect(saved?.sampleSource == nil)
    }

    @Test func 샘플원곡이있는기록을열었을때_곡제목을고쳐저장하면_바뀐값으로덮어쓰는지() async throws {
        // given
        let item = makeItem(id: "s1", sampleSource: SampleSource(artist: "James Brown", title: "Funky Drummer"))
        try await repository.add(item)
        await open(.edit(item))

        // when
        await send(.sampleTitleChanged("The Payback"))
        await send(.saveTapped)

        // then
        let saved = try await repository.fetchItems().first { $0.id == item.id }
        #expect(saved?.sampleSource == SampleSource(artist: "James Brown", title: "The Payback"))
    }

    @Test func 샘플원곡이100자를넘을때_저장하면_입력오류알럿을띄우고저장하지않는지() async throws {
        // given
        await open()
        await fillValidTrack()
        await send(.sampleTitleChanged(String(repeating: "가", count: 101)))

        // when
        await send(.saveTapped)

        // then
        #expect(state.alert == .sampleSourceTooLong)
        #expect(state.alert?.title == "입력 오류")
        #expect(state.isSaving == false)
        #expect(try await repository.fetchItems() == [savedItem])
    }

    @Test func 저장된기록에서샘플원곡만적었을때_닫기를누르면_확인창을띄우는지() async {
        // given
        await open(.edit(savedItem))
        await send(.sampleArtistChanged("James Brown"))

        // when
        await send(.closeTapped)

        // then
        #expect(state.dismissConfirmation == ArchiveEditorDismissConfirmation(canSave: true))
        #expect(listener.closeCount == 0)
    }

    // MARK: - 여기서 디깅(DIG-003-A)

    @Test(arguments: [savedItem, makeItem(id: "a1", kind: .album)])
    func 저장한기록일때_여기서디깅을누르면_그기록에서디깅을요청하는지(item: ArchiveItem) async {
        // given
        await open(.edit(item))

        // when
        await send(.digTapped)

        // then
        #expect(state.canDig)
        #expect(listener.diggingItems == [item])
    }

    @Test func 새기록일때_디깅할수없는지() async {
        // when / then
        await open()
        #expect(state.canDig == false)
    }

    @Test func 저장하지않은변경이있을때_여기서디깅을누르면_저장할지먼저묻는지() async {
        // given
        await open(.edit(savedItem))
        await send(.titleChanged("Alison"))

        // when
        await send(.digTapped)

        // then
        #expect(state.dismissConfirmation == ArchiveEditorDismissConfirmation(canSave: true, startsDigging: true))
        #expect(listener.diggingItems.isEmpty)
    }

    @Test func 디깅전확인창이떠있을때_저장을고르면_저장한기록에서디깅을요청하는지() async {
        // given
        await open(.edit(savedItem))
        await send(.titleChanged("Alison"))
        await send(.digTapped)

        // when
        await send(.digConfirmed(savesChanges: true))
        await runUntil { !listener.diggingItems.isEmpty }

        // then
        #expect(listener.savedItems.map(\.title) == ["Alison"])
        #expect(listener.diggingItems.map(\.title) == ["Alison"])
    }

    @Test func 디깅전확인창이떠있을때_버리기를고르면_저장하지않고원래기록에서디깅을요청하는지() async {
        // given
        await open(.edit(savedItem))
        await send(.titleChanged("Alison"))
        await send(.digTapped)

        // when
        await send(.digConfirmed(savesChanges: false))

        // then
        #expect(listener.savedItems.isEmpty)
        #expect(listener.diggingItems == [savedItem])
    }

    // MARK: - 크레이트에서 기록(DIG-004-F, DIG-005-C)

    @Test func 크레이트의곡으로열면_곡정보와발견경로를채우는지() async {
        // given / when
        await open(.crateItem(crateItem))

        // then
        #expect(state.screenTitle == "새 기록 추가")
        #expect(state.draft.title == "Rutti")
        #expect(state.draft.albumTitle == "Pygmalion")
        #expect(state.draft.discoveryPath == crateItem.discoveryPath)
        #expect(state.hasUnsavedChanges == false)
    }

    @Test func 크레이트의곡으로열었을때_저장하면_발견경로를남기고크레이트에서빼는지() async throws {
        // given
        await open(.crateItem(crateItem))
        await send(.genreAdded(id: "shoegaze"))

        // when
        await send(.saveTapped)
        await runUntil { !listener.savedItems.isEmpty }

        // then
        #expect(listener.savedItems.first?.discoveryPath == crateItem.discoveryPath)
        #expect(try await crate.fetchItems().isEmpty)
    }

    @Test func 같은기록이이미있을때_크레이트의곡을저장하면_중복을알리고크레이트에남기는지() async throws {
        // given
        try await repository.add(ArchiveItem(
            id: ArchiveItemID("a2"), kind: .track, title: "Rutti", artist: "Slowdive", genreIDs: ["shoegaze"],
            rating: 4, listenDate: now, albumTitle: "Pygmalion"
        ))
        await open(.crateItem(crateItem))
        await send(.genreAdded(id: "shoegaze"))

        // when
        await send(.saveTapped)
        await runUntil { state.alert != nil }

        // then
        guard case .duplicate = state.alert else {
            Issue.record("중복 알림이 아니다: \(String(describing: state.alert))")
            return
        }
        #expect(try await crate.fetchItems() == [crateItem])
    }
}
