import RIBs
import SharedAppRoot
import SharedArchiveData
import SharedArchiveDomain
import SharedArchiveTesting
import SharedFeatureArchiveEditorInterface
import SharedFeatureArchiveEditorTesting
import SharedFeatureArchiveFolderDetailTesting
import SharedFeatureCrateInterface
import SharedFeatureCrateTesting
import SharedFeatureDiggingInterface
import SharedFeatureDiggingTesting
import SharedNetworkInfrastructure
import SharedNetworkTesting
import SharedSearchDomain
import SharedTimeTesting
import Testing

private let alison = makeItem(
    id: "alison", title: "Alison", artist: "Slowdive", genreIDs: ["shoegaze"],
    platformIDs: ["itunes.release": "55", "itunes.artist": "528315"],
    sampleSource: SampleSource(artist: "Slowdive", title: "Alison")
)

/// 아티스트 앨범 조회(iTunes Lookup) 응답. 첫 결과는 아티스트 자신이다.
private let albumsJSON = """
{"results":[
 {"wrapperType":"artist","artistId":528315,"artistName":"Slowdive"},
 {"wrapperType":"collection","artistId":528315,"collectionId":55,"collectionName":"Souvlaki","artistName":"Slowdive"},
 {"wrapperType":"collection","artistId":528315,"collectionId":66,"collectionName":"Pygmalion","artistName":"Slowdive"}
]}
"""
private let tracksJSON = """
{"results":[
 {"wrapperType":"collection","artistId":528315,"collectionId":66,"collectionName":"Pygmalion","artistName":"Slowdive"},
 {"wrapperType":"track","kind":"song","artistId":528315,"trackId":201,"collectionId":66,"trackName":"Rutti",
  "collectionName":"Pygmalion","artistName":"Slowdive","previewUrl":"https://p/rutti.m4a"}
]}
"""

private let songsJSON = """
{"results":[
 {"wrapperType":"track","kind":"song","artistId":528315,"trackId":101,"collectionId":55,"trackName":"Alison",
  "collectionName":"Souvlaki","artistName":"Slowdive","previewUrl":"https://p/alison.m4a"}
]}
"""

/// 디깅 연결(DIG-003~005): 기록 화면 → 디깅 → 크레이트 → 다시 디깅·기록.
@MainActor
final class DiggingRoutingTests {
    private let factory = FakeAppViewFactory()
    private let crateLocal = InMemoryCrateLocalDataSource()
    private var crate: CrateRepositoryImpl { CrateRepositoryImpl(local: crateLocal) }
    private var app: AppRoot<FakeAppViewFactory>?
    private var previewPlayer: FakeAudioPreviewPlayer?

    private var root: FakeRootView { factory.root }
    private var stackCount: Int { stackCount(.archive) }
    private func stackCount(_ tab: RootTab) -> Int { root.children(in: .stack(tab)).count }
    private var diggingState: DiggingViewState? { factory.diggings.views.last?.state }
    private var crateState: CrateViewState? { factory.crates.views.last?.state }

    private func start(iTunes: [Result<HTTPResponse, HTTPTransportError>] = [response(200, albumsJSON), response(200, tracksJSON)]) async {
        let (environment, _) = makeEnvironment(items: [alison], iTunes: iTunes, crate: crateLocal)
        previewPlayer = environment.audioPreviewPlayer as? FakeAudioPreviewPlayer
        let app = AppRoot(viewFactory: factory, environment: environment)
        app.start(host: FakeHost())
        self.app = app
        factory.archive.views[0].onAction?(.appeared)
        await runUntil { factory.archive.views[0].state?.items.isEmpty == false }
    }

    /// 통계 탭에서 아티스트 기록 목록 시트를 연다(ARC-024).
    private func openArtistFolder() async {
        root.select(.stats)
        factory.stats.views[0].onAction?(.appeared)
        await runUntil { factory.stats.views[0].state != .loading }
        factory.stats.views[0].onAction?(.artistTapped(key: ArtistName.key("Slowdive")))
        await runCurrent()
    }

    private enum Sheet { case artistFolder, editor }

    private var hiddenSheets: [Sheet] {
        root.hidden.compactMap {
            if $0 is FakeArchiveFolderDetailView { return .artistFolder }
            return $0 is FakeArchiveEditorView ? .editor : nil
        }
    }

    /// 기록 화면을 열고 `여기서 디깅`을 누른다.
    private func dig() async {
        factory.archive.views[0].onAction?(.itemTapped(id: alison.id))
        await runCurrent()
        factory.editors.views.last?.onAction?(.digTapped)
        await runCurrent()
    }

    private func digging(_ action: DiggingViewAction) async {
        factory.diggings.views.last?.onAction?(action)
        await runCurrent()
    }

    private func crate(_ action: CrateViewAction) async {
        factory.crates.views.last?.onAction?(action)
        await runCurrent()
    }

    private var release: DiggingRelease? {
        guard case .clues(_, .releases(let releases)) = diggingState?.content else { return nil }
        return releases.first
    }

    private let trackID = CatalogID(provider: "itunes", value: "201")

    /// 디깅 화면에서 Pygmalion을 펼쳐 수록곡이 나올 때까지 기다린다.
    private func expandRelease() async {
        await digging(.clueTapped(.artistAlbums))
        await runUntil { release != nil }
        guard let release else { return }
        await digging(.releaseTapped(id: release.id))
        await runUntil { self.release?.tracks == nil ? false : self.release?.tracks != .loading }
    }

    /// 디깅 화면에서 Pygmalion의 첫 곡을 담고 크레이트를 연다.
    private func addTrackAndOpenCrate() async {
        await expandRelease()
        await digging(.addToCrateTapped(trackID: trackID))
        await runUntil { diggingState?.crateTrackIDs == [trackID] }
        await digging(.crateTapped)
        await runUntil { entry != nil }
    }

    private var entry: CrateEntry? {
        guard case .loaded(let entries) = crateState?.content else { return nil }
        return entries.first
    }

    @Test func 기록화면이열려있을때_여기서디깅을누르면_시트를내리고아카이브탭스택에디깅화면을쌓는지() async {
        // given
        await start()

        // when
        await dig()

        // then
        #expect(root.children(in: .modal).isEmpty)
        #expect(stackCount == 1)
        #expect(root.visibleTab == .archive)
        #expect(diggingState?.originTitle == "Alison")
    }

    @Test func 통계의아티스트기록시트에서_여기서디깅을누르면_아래시트부터모두내리고통계탭스택에쌓는지() async {
        // given
        await start()
        await openArtistFolder()

        // when
        await dig()

        // then
        #expect(hiddenSheets == [.artistFolder, .editor])
        #expect(root.dismissSheetsCount == 1)
        #expect(root.children(in: .modal).isEmpty)
        #expect(root.visibleTab == .stats)
        #expect(stackCount(.stats) == 1)
        #expect(stackCount(.archive) == 0)
    }

    @Test func 통계의아티스트기록시트에서고친기록을_저장하고디깅하면_아래시트부터모두내리고목록을맞추는지() async {
        // given
        await start()
        await openArtistFolder()
        factory.archive.views[0].onAction?(.itemTapped(id: alison.id))
        await runCurrent()
        let editor = factory.editors.views.last
        editor?.onAction?(.titleChanged("Souvlaki Space Station"))
        editor?.onAction?(.digTapped)

        // when
        editor?.onAction?(.digConfirmed(savesChanges: true))
        await runUntil { factory.archive.views[0].state?.items.first?.title == "Souvlaki Space Station" }

        // then
        #expect(hiddenSheets == [.artistFolder, .editor])
        #expect(factory.archive.views[0].state?.items.first?.title == "Souvlaki Space Station")
        #expect(diggingState?.originTitle == "Souvlaki Space Station")
    }

    @Test func 지도의세부장르시트에서연기록일때_여기서디깅을누르면_지도시트도닫고지도탭스택에쌓는지() async {
        // given
        await start()
        root.select(.genreMap)
        let map = factory.genreMaps.views[0]
        map.onAction?(.appeared)
        await runUntil { map.state?.genres.isEmpty == false }
        map.onAction?(.genreTapped(id: "shoegaze"))
        map.onAction?(.archiveItemTapped(id: alison.id))
        await runCurrent()

        // when
        factory.editors.views.last?.onAction?(.digTapped)
        await runCurrent()

        // then
        #expect(map.state?.sheet == nil)
        #expect(root.dismissSheetsCount == 1)
        #expect(root.children(in: .modal).isEmpty)
        #expect(root.visibleTab == .genreMap)
        #expect(stackCount(.genreMap) == 1)
        #expect(stackCount(.archive) == 0)
    }

    @Test func 디깅화면에서_곡을담고크레이트를열면_담은곡을보이는지() async {
        // given
        await start()
        await dig()

        // when
        await addTrackAndOpenCrate()

        // then
        #expect(stackCount == 2)
        #expect(entry?.item.track.title == "Rutti")
        #expect(entry?.item.discoveryPath == DiscoveryPath(originTitle: "Alison", originArtist: "Slowdive", clue: "이 아티스트의 다른 앨범"))
    }

    @Test func 크레이트가열려있을때_담은곡에서디깅하면_발매를다시찾지않고화면을쌓는지() async throws {
        // given
        await start()
        await dig()
        await addTrackAndOpenCrate()

        // when
        await crate(.digTapped(id: try #require(entry).id))

        // then
        #expect(stackCount == 3)
        #expect(diggingState?.originTitle == "Rutti")
        #expect(diggingState?.content == .clues(selected: nil, result: nil))
    }

    @Test func 크레이트가열려있을때_곡을기록하면_크레이트와디깅화면의담긴표시에서빠지는지() async throws {
        // given
        await start()
        await dig()
        await addTrackAndOpenCrate()
        await crate(.recordTapped(id: try #require(entry).id))
        let editor = try #require(factory.editors.views.last)
        editor.onAction?(.appeared)
        editor.onAction?(.genreAdded(id: "shoegaze"))
        await runCurrent()

        // when
        editor.onAction?(.saveTapped)
        await runUntil { crateState?.content == .loaded([]) && diggingState?.crateTrackIDs.isEmpty == true }

        // then
        #expect(crateState?.content == .loaded([]))
        #expect(diggingState?.crateTrackIDs.isEmpty == true)
        #expect(root.children(in: .modal).isEmpty)
        #expect(stackCount == 2)
    }

    /// 기록 시트 미리듣기와 디깅이 같은 카탈로그를 써야 분당 20회 한도와 캐시를 나눠 쓴다(COM-009-H).
    /// 카탈로그가 따로면 두 번째 조회가 남은 응답이 없어 실패한다.
    @Test func 기록시트에서미리들은검색을_디깅에서다시하면_같은카탈로그의캐시를쓰는지() async {
        // given
        await start(iTunes: [response(200, songsJSON)])
        factory.archive.views[0].onAction?(.itemTapped(id: alison.id))
        await runCurrent()
        let editor = factory.editors.views.last
        editor?.onAction?(.previewTapped)
        await runUntil { if case .playing = editor?.state?.preview { true } else { false } }
        editor?.onAction?(.digTapped)
        await runCurrent()

        // when
        await digging(.clueTapped(.sampleSource))
        await runUntil { diggingState?.content != .clues(selected: .sampleSource, result: .loading) }

        // then
        guard case .clues(_, .tracks(let tracks)) = diggingState?.content else {
            Issue.record("샘플 원곡 결과가 아니다: \(String(describing: diggingState?.content))")
            return
        }
        #expect(tracks.map(\.title) == ["Alison"])
    }

    // MARK: - 장르 지도에서 시작(MAP-002)

    /// 탭바로 지도에 가서 세부장르 시트를 연다.
    private func openMapSheet(genreID: String) async {
        root.select(.genreMap)
        let map = factory.genreMaps.views[0]
        map.onAction?(.appeared)
        await runUntil { map.state?.genres.isEmpty == false }
        map.onAction?(.genreTapped(id: genreID))
    }

    /// 지도에서 세부장르 시트의 `여기서 디깅`을 누른다.
    private func digOnMap(genreID: String) async {
        await openMapSheet(genreID: genreID)
        factory.genreMaps.views[0].onAction?(.digTapped)
        await runCurrent()
    }

    /// 지도에서 `shoegaze`로 디깅하고 발매가 나올 때까지 기다린다.
    private func digShoegaze() async {
        await digOnMap(genreID: "shoegaze")
        await runUntil { if case .clues(.genre, .releases) = diggingState?.content { true } else { false } }
    }

    @Test func 지도의세부장르시트가열려있을때_디깅을누르면_시트를닫고지도탭스택에그장르의발매를보이는지() async {
        // given
        await start()

        // when
        await digShoegaze()

        // then
        #expect(factory.genreMaps.views[0].state?.sheet == nil)
        #expect(root.visibleTab == .genreMap)
        #expect(stackCount(.genreMap) == 1)
        #expect(stackCount(.archive) == 0)
        guard case .clues(.genre("Shoegaze"), .releases(let releases)) = diggingState?.content else {
            Issue.record("장르의 발매가 아니다: \(String(describing: diggingState?.content))")
            return
        }
        #expect(Set(releases.map(\.album.title)) == ["Souvlaki", "Pygmalion"])
    }

    @Test func 지도에서연디깅일때_닫으면_지도탭첫화면에남는지() async {
        // given
        await start()
        await digShoegaze()

        // when
        await digging(.closeTapped)

        // then
        #expect(root.visibleTab == .genreMap)
        #expect(stackCount(.genreMap) == 0)
    }

    @Test func 지도에서연디깅위에크레이트가있을때_크레이트를닫으면_디깅화면에남는지() async {
        // given
        await start()
        await digShoegaze()
        await digging(.crateTapped)

        // when
        await crate(.closeTapped)

        // then
        #expect(root.visibleTab == .genreMap)
        #expect(root.children(in: .stack(.genreMap)).first is FakeDiggingView)
        #expect(stackCount(.genreMap) == 1)
    }

    @Test func 지도에서연디깅이열려있을때_지도에서다른장르로디깅하면_새디깅화면만남는지() async {
        // given
        await start()
        await digShoegaze()

        // when
        await digOnMap(genreID: "dream-pop")

        // then
        #expect(stackCount(.genreMap) == 1)
        #expect(root.replaceCount == 1)
        #expect(root.children(in: .stack(.genreMap)).first === factory.diggings.views.last)
        #expect(root.visibleTab == .genreMap)
        guard case .clues(.genre("Dream Pop"), _) = diggingState?.content else {
            Issue.record("새로 고른 장르가 아니다: \(String(describing: diggingState?.content))")
            return
        }
    }

    @Test func 아카이브탭에디깅과크레이트가열려있을때_지도에서디깅하면_아카이브탭화면을그대로두는지() async {
        // given
        await start()
        await dig()
        await digging(.crateTapped)

        // when
        await digOnMap(genreID: "shoegaze")

        // then
        #expect(stackCount(.archive) == 2)
        #expect(stackCount(.genreMap) == 1)
        #expect(root.children(in: .stack(.genreMap)).first === factory.diggings.views.last)
    }

    @Test func 지도에서연디깅이열려있을때_지도시트의기록에서디깅하고닫으면_지도탭첫화면에남는지() async {
        // given
        await start()
        await digShoegaze()
        await openMapSheet(genreID: "shoegaze")
        factory.genreMaps.views[0].onAction?(.archiveItemTapped(id: alison.id))
        await runCurrent()
        factory.editors.views.last?.onAction?(.digTapped)
        await runCurrent()

        // when
        await digging(.closeTapped)

        // then
        #expect(stackCount(.genreMap) == 0)
        #expect(root.visibleTab == .genreMap)
    }

    @Test func 디깅화면에서곡을듣고있을때_지도에서디깅하면_듣던곡을멈추는지() async {
        // given
        await start()
        await dig()
        await expandRelease()
        await digging(.previewTapped(trackID: trackID))
        await runUntil { previewPlayer?.playedURLs == ["https://p/rutti.m4a"] }

        // when
        await digOnMap(genreID: "shoegaze")

        // then
        #expect(previewPlayer?.stopCount == 1)
        #expect(stackCount(.archive) == 1)
    }

    // MARK: - 탭마다 따로 쌓는 디깅·크레이트(DIG-003-K)

    /// 지도 스택에 디깅, 아카이브 스택에 크레이트를 두고 아카이브 탭을 본다.
    private func openDiggingOnMapAndCrateOnArchive() async {
        await digShoegaze()
        root.select(.archive)
        factory.archive.views[0].onAction?(.crateTapped)
        await runCurrent()
    }

    @Test func 지도에서연디깅일때_크레이트를누르면_지도탭스택에쌓는지() async {
        // given
        await start()
        await digShoegaze()

        // when
        await digging(.crateTapped)

        // then
        #expect(stackCount(.genreMap) == 2)
        #expect(root.children(in: .stack(.genreMap)).last is FakeCrateView)
        #expect(stackCount(.archive) == 0)
    }

    @Test func 지도탭에디깅과크레이트가쌓였을때_담은곡에서디깅하면_앞의화면을두고그위에쌓는지() async throws {
        // given
        try await crate.add(makeCrateItem(id: "c1"))
        await start()
        await digShoegaze()
        await digging(.crateTapped)
        await runUntil { entry != nil }

        // when
        await crate(.digTapped(id: CrateItemID("c1")))

        // then
        #expect(stackCount(.genreMap) == 3)
        #expect(root.children(in: .stack(.genreMap)).last === factory.diggings.views.last)
        #expect(root.visibleTab == .genreMap)
    }

    @Test func 지도에서연디깅이있을때_아카이브탭에서기록으로디깅하면_지도탭디깅은그대로두는지() async {
        // given
        await start()
        await digShoegaze()
        root.select(.archive)

        // when
        await dig()

        // then
        #expect(stackCount(.genreMap) == 1)
        #expect(stackCount(.archive) == 1)
        #expect(root.replaceCount == 0)
    }

    /// 아카이브 홈에서 Alison이 담긴 크레이트를 연다.
    private func openCrateWithAlison() async throws {
        let track = CrateTrack(title: "Alison", artist: "Slowdive")
        try await crate.add(makeCrateItem(id: "c1", track: track))
        await start(iTunes: [response(200, songsJSON)])
        factory.archive.views[0].onAction?(.crateTapped)
        await runUntil { entry != nil }
    }

    @Test func 아카이브탭크레이트에서곡을듣고있을때_통계탭에서디깅하면_크레이트는두고듣던곡만멈추는지() async throws {
        // given
        try await openCrateWithAlison()
        await crate(.previewTapped(id: CrateItemID("c1")))
        await runUntil { previewPlayer?.playedURLs == ["https://p/alison.m4a"] }
        await openArtistFolder()

        // when
        await dig()

        // then
        #expect(stackCount(.archive) == 1)
        #expect(stackCount(.stats) == 1)
        #expect(previewPlayer?.stopCount == 1)
        #expect(crateState?.preview == .idle)
    }

    @Test func 아카이브탭크레이트에서들을곡을찾는중일때_통계탭에서디깅하면_뒤늦게재생하지않는지() async throws {
        // given
        try await openCrateWithAlison()
        await openArtistFolder()
        factory.archive.views[0].onAction?(.itemTapped(id: alison.id))
        factory.crates.views.last?.onAction?(.previewTapped(id: CrateItemID("c1")))

        // when
        factory.editors.views.last?.onAction?(.digTapped)
        for _ in 0..<20 { await runCurrent() }

        // then
        #expect(stackCount(.stats) == 1)
        #expect(previewPlayer?.playedURLs.isEmpty == true)
        #expect(crateState?.preview == .idle)
    }

    @Test func 지도에서연디깅이있을때_아카이브탭에서크레이트를열면_지도탭디깅은그대로두는지() async {
        // given
        await start()
        await digShoegaze()
        root.select(.archive)

        // when
        factory.archive.views[0].onAction?(.crateTapped)
        await runCurrent()

        // then
        #expect(stackCount(.genreMap) == 1)
        #expect(root.children(in: .stack(.archive)).first is FakeCrateView)
    }

    /// 가장자리 쓸기 전환이 끝나기 전에 탭을 옮기면 닫힘이 다른 탭에서 도착한다.
    @Test func 두탭에화면이쌓였을때_보이지않는탭의화면이닫히면_그탭의화면만빼는지() async {
        // given
        await start()
        await openDiggingOnMapAndCrateOnArchive()

        // when
        await digging(.closeTapped)

        // then
        #expect(stackCount(.genreMap) == 0)
        #expect(stackCount(.archive) == 1)
    }

    @Test func 두탭에화면이쌓였을때_뒤로가기를누르면_보이는탭의화면만빼는지() async {
        // given
        await start()
        await openDiggingOnMapAndCrateOnArchive()

        // when
        let handled = app?.handleBackPress()

        // then
        #expect(handled == true)
        #expect(stackCount(.archive) == 0)
        #expect(stackCount(.genreMap) == 1)
    }

    @Test func 아카이브탭에디깅이쌓였을때_지도탭에서뒤로가기를누르면_아무화면도빼지않는지() async {
        // given
        await start()
        await dig()
        root.select(.genreMap)

        // when
        let handled = app?.handleBackPress()

        // then
        #expect(handled == false)
        #expect(stackCount(.archive) == 1)
    }

    @Test func 두탭에화면이쌓였을때_크레이트에서곡을빼면_다른탭디깅의담긴표시도빠지는지() async throws {
        // given
        await start()
        await dig()
        await expandRelease()
        await digging(.addToCrateTapped(trackID: trackID))
        await runUntil { diggingState?.crateTrackIDs == [trackID] }
        root.select(.stats)
        await digging(.crateTapped)
        await runUntil { entry != nil }

        // when
        await crate(.removeTapped(id: try #require(entry).id))
        await runUntil { diggingState?.crateTrackIDs.isEmpty == true }

        // then
        #expect(stackCount(.stats) == 1)
        #expect(stackCount(.archive) == 1)
        #expect(diggingState?.crateTrackIDs.isEmpty == true)
    }

    // MARK: - 아카이브 홈에서 크레이트 열기(DIG-004-J)

    @Test func 아카이브홈에서_크레이트를두번누르면_담은곡을보이는화면을하나만쌓는지() async throws {
        // given
        try await crate.add(makeCrateItem(id: "c1"))
        await start()

        // when
        factory.archive.views[0].onAction?(.crateTapped)
        factory.archive.views[0].onAction?(.crateTapped)
        await runUntil { entry != nil }

        // then
        #expect(stackCount == 1)
        #expect(entry?.id == CrateItemID("c1"))
    }

    @Test func 크레이트가열려있을때_곡을빼면_아카이브홈의곡수도줄어드는지() async throws {
        // given
        try await crate.add(makeCrateItem(id: "c1"))
        await start()
        await runUntil { factory.archive.views[0].state?.crateCount == 1 }
        factory.archive.views[0].onAction?(.crateTapped)
        await runUntil { entry != nil }

        // when
        await crate(.removeTapped(id: CrateItemID("c1")))
        await runUntil { factory.archive.views[0].state?.crateCount == 0 }

        // then
        #expect(factory.archive.views[0].state?.crateCount == 0)
    }

    @Test func 디깅과크레이트가쌓였을때_뒤로가기를누르면_맨위화면만빼는지() async {
        // given
        await start()
        await dig()
        await digging(.crateTapped)

        // when
        let handled = app?.handleBackPress()

        // then
        #expect(handled == true)
        #expect(stackCount == 1)
        #expect(root.children(in: .stack(.archive)).first is FakeDiggingView)
    }

    @Test func 디깅화면에서_닫기를누르면_디깅화면을빼는지() async {
        // given
        await start()
        await dig()

        // when
        await digging(.closeTapped)

        // then
        #expect(stackCount == 0)
    }
}
