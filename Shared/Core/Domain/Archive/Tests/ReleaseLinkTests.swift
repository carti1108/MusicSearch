import SharedArchiveDomain
import SharedArchiveTesting
import Testing

private let souvlaki = ReleaseLink(provider: "itunes", releaseID: "55", artistID: "528315")

/// 기록과 외부 발매 연결(DIG-006-E).
struct ReleaseLinkTests {
    @Test func 발매를연결하면_이미있는플랫폼ID를두고발매와아티스트ID를더하는지() {
        // given
        let item = makeItem(id: "alison", platformIDs: ["itunes": "101", "spotify": "abc"])

        // when
        let linked = item.linked(to: souvlaki)

        // then
        #expect(linked.platformIDs == ["itunes": "101", "spotify": "abc", "itunes.release": "55", "itunes.artist": "528315"])
        #expect(ReleaseLink(platformIDs: linked.platformIDs) == souvlaki)
    }

    @Test(arguments: [
        [:],
        ["itunes": "101"],
        ["itunes.release": "55"],
        ["itunes.release": "55", "spotify.artist": "528315"],
    ])
    func 발매와아티스트ID가모두있지않을때_연결을읽으면_없다고보는지(platformIDs: [String: String]) {
        // when / then
        #expect(ReleaseLink(platformIDs: platformIDs) == nil)
    }
}

struct LinkReleaseUseCaseTests {
    @Test func 화면을연뒤기록을고쳤을때_연결을저장하면_고친값을두고연결만더하는지() async throws {
        // given
        let edited = makeItem(id: "alison", rating: 5, platformIDs: ["itunes": "101"])
        let other = makeItem(id: "other")
        let repository = InMemoryArchiveRepository(items: [edited, other])

        // when
        try await LinkReleaseUseCaseImpl(repository: repository).execute(souvlaki, recordID: edited.id)

        // then
        #expect(try await repository.fetchItems() == [edited.linked(to: souvlaki), other])
    }

    @Test func 기록이지워졌을때_연결을저장하면_없는기록오류를던지는지() async {
        // given
        let useCase = LinkReleaseUseCaseImpl(repository: InMemoryArchiveRepository())

        // when / then
        await #expect(throws: ArchiveRepositoryError.itemNotFound(ArchiveItemID("alison"))) {
            try await useCase.execute(souvlaki, recordID: ArchiveItemID("alison"))
        }
    }
}
