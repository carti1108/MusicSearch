import SharedArchiveDomain
import SharedArchiveTesting
import Testing

private func collect(_ stream: AsyncStream<ExportProgress>) async -> [ExportProgress] {
    var result: [ExportProgress] = []
    for await progress in stream { result.append(progress) }
    return result
}

/// 플레이리스트 내보내기 규칙(ARC-011~013).
@MainActor
final class ExportPlaylistUseCaseTests {
    private let service = FakeMusicPlaylistService()

    private var useCase: ExportPlaylistUseCaseImpl {
        ExportPlaylistUseCaseImpl(playlistService: service)
    }

    /// 음악 앱 ID가 있는 기록 `count`개.
    private func identifiedItems(_ count: Int) -> [ArchiveItem] {
        (0..<count).map { makeItem(id: "\($0)", platformIDs: ["spotify": "s\($0)"]) }
    }

    @Test func 연결된계정이없을때_내보내면_인증오류로끝나는지() async {
        // given
        service.createError = .unauthenticated

        // when
        let progress = await collect(useCase.execute(items: identifiedItems(1), playlistName: "P"))

        // then
        #expect(progress == [ExportProgress(totalCount: 1, currentCount: 0, isComplete: true, fatalError: .unauthenticated)])
    }

    @Test func 플레이리스트를만들지못할때_내보내면_곡을찾지않고생성실패로끝나는지() async {
        // given
        service.createError = .playlistCreationFailed

        // when
        let progress = await collect(useCase.execute(items: [makeItem(id: "a")], playlistName: "P"))

        // then
        #expect(progress == [ExportProgress(totalCount: 1, currentCount: 0, isComplete: true, fatalError: .playlistCreationFailed)])
        #expect(service.searchedTitles.isEmpty)
    }

    @Test func 음악앱ID가있을때_내보내면_검색하지않고그ID를더하는지() async {
        // given
        let items = [makeItem(id: "a", platformIDs: ["spotify": "abc"])]

        // when
        let progress = await collect(useCase.execute(items: items, playlistName: "P"))

        // then
        #expect(service.searchedTitles.isEmpty)
        #expect(service.createdPlaylistNames == ["P"])
        #expect(service.addedBatches == [["abc"]])
        #expect(progress.last == ExportProgress(totalCount: 1, currentCount: 1, isComplete: true))
    }

    @Test func 음악앱ID가없을때_내보내면_제목과아티스트로찾은곡을더하는지() async {
        // given
        service.searchResults = ["Alison": "found"]
        let items = [makeItem(id: "a", title: "Alison", artist: "Slowdive")]

        // when
        _ = await collect(useCase.execute(items: items, playlistName: "P"))

        // then
        #expect(service.addedBatches == [["found"]])
    }

    @Test func 검색결과가없을때_내보내면_그항목을찾지못함으로세는지() async {
        // given
        let items = [makeItem(id: "a")]

        // when
        let progress = await collect(useCase.execute(items: items, playlistName: "P"))

        // then
        #expect(progress.last == ExportProgress(
            totalCount: 1, currentCount: 1, failures: [ExportFailure(itemID: ArchiveItemID("a"), error: .trackNotFound)], isComplete: true
        ))
    }

    @Test func 한곡의검색이실패할때_내보내면_그항목만실패로세고나머지를더하는지() async {
        // given
        service.failingSearchTitles = ["Alison"]
        let items = [makeItem(id: "a", title: "Alison"), makeItem(id: "b", platformIDs: ["spotify": "s"])]

        // when
        let progress = await collect(useCase.execute(items: items, playlistName: "P"))

        // then
        #expect(service.addedBatches == [["s"]])
        #expect(progress.last == ExportProgress(
            totalCount: 2, currentCount: 2, failures: [ExportFailure(itemID: ArchiveItemID("a"), error: .searchFailed)], isComplete: true
        ))
    }

    @Test func 곡을처리할때마다_진행건수를하나씩올리는지() async {
        // given / when
        let progress = await collect(useCase.execute(items: identifiedItems(2), playlistName: "P"))

        // then
        #expect(progress == [
            ExportProgress(totalCount: 2, currentCount: 1),
            ExportProgress(totalCount: 2, currentCount: 2),
            ExportProgress(totalCount: 2, currentCount: 2, isComplete: true),
        ])
    }

    @Test func 곡이250개일때_내보내면_100곡씩나눠더하는지() async {
        // given
        let items = identifiedItems(250)

        // when
        _ = await collect(useCase.execute(items: items, playlistName: "P"))

        // then
        #expect(service.addedBatches.map(\.count) == [100, 100, 50])
        #expect(service.addedBatches.flatMap { $0 } == (0..<250).map { "s\($0)" })
    }

    @Test func 곡이100개일때_내보내면_빈묶음을더보내지않는지() async {
        // given
        let items = identifiedItems(100)

        // when
        _ = await collect(useCase.execute(items: items, playlistName: "P"))

        // then
        #expect(service.addedBatches.map(\.count) == [100])
    }

    @Test func 첫묶음을더하지못할때_내보내면_다음묶음을보내고첫묶음을실패로세는지() async {
        // given
        service.failingAddCalls = [0]
        let items = identifiedItems(150)

        // when
        let progress = await collect(useCase.execute(items: items, playlistName: "P"))

        // then
        #expect(service.addedBatches == [(100..<150).map { "s\($0)" }])
        #expect(progress.last == ExportProgress(
            totalCount: 150, currentCount: 150,
            failures: items.prefix(100).map { ExportFailure(itemID: $0.id, error: .unknown) }, isComplete: true
        ))
    }

    @Test func 마지막묶음을더하지못할때_내보내면_마지막묶음만실패로세고완료하는지() async {
        // given
        service.failingAddCalls = [1]
        let items = identifiedItems(150)

        // when
        let progress = await collect(useCase.execute(items: items, playlistName: "P"))

        // then
        #expect(service.addedBatches == [(0..<100).map { "s\($0)" }])
        #expect(progress.last == ExportProgress(
            totalCount: 150, currentCount: 150,
            failures: items.suffix(50).map { ExportFailure(itemID: $0.id, error: .unknown) }, isComplete: true
        ))
    }

    @Test func 첫묶음을더하는중일때_스트림을그만읽으면_다음묶음을보내지않는지() async {
        // given
        service.holdsAdds = true
        let stream = useCase.execute(items: identifiedItems(250), playlistName: "P")
        let reader = Task { await collect(stream) }
        await yieldUntilIdle()

        // when
        reader.cancel()
        service.releaseAdds()
        await yieldUntilIdle()

        // then
        #expect(service.addedBatches.map(\.count) == [100])
    }

    @Test func 스트림을읽지않고버리면_플레이리스트를만들지않는지() async {
        // given / when
        _ = useCase.execute(items: identifiedItems(1), playlistName: "P")
        await yieldUntilIdle()

        // then
        #expect(service.createdPlaylistNames.isEmpty)
    }

    /// 메인 액터에 쌓인 내보내기 작업이 멈추거나 끝날 때까지 양보한다.
    private func yieldUntilIdle() async {
        for _ in 0..<100 { await Task.yield() }
    }
}
