import SharedArchiveDomain
import SharedArchiveTesting
import Testing

struct ArchiveRecordIndexTests {
    @Test func 접미사가붙은앨범이저장돼있을때_접미사없는이름으로찾으면_그기록인지() {
        // given
        let saved = makeItem(id: "a", kind: .album, title: "Alison - Single", artist: "Slowdive")
        let index = ArchiveRecordIndex(items: [saved])

        // when
        let found = index.existing(ArchiveRecordKey(kind: .album, title: "Alison", artist: "Slowdive"))

        // then
        #expect(found == saved)
    }

    @Test func 접미사가붙은곡일때_열쇠를만들면_접미사를떼지않는지() {
        // when / then
        #expect(
            ArchiveRecordKey(kind: .track, title: "Alison - Single", artist: "a")
                != ArchiveRecordKey(kind: .track, title: "Alison", artist: "a")
        )
    }

    @Test func 대소문자와공백만다른기록이있을때_찾으면_그기록인지() {
        // given
        let saved = makeItem(id: "a", kind: .track, title: "Alison", artist: "Slowdive")
        let index = ArchiveRecordIndex(items: [saved])

        // when
        let found = index.existing(ArchiveRecordKey(kind: .track, title: " alison ", artist: "SLOW DIVE"))

        // then
        #expect(found == saved)
    }

    @Test func 종류가다른기록만있을때_찾으면_없는지() {
        // given
        let index = ArchiveRecordIndex(items: [makeItem(id: "a", kind: .album, title: "Alison", artist: "Slowdive")])

        // when
        let found = index.existing(ArchiveRecordKey(kind: .track, title: "Alison", artist: "Slowdive"))

        // then
        #expect(found == nil)
    }

    @Test func 같은기록이여럿일때_찾으면_가장최근에들은기록인지() {
        // given
        let older = makeItem(id: "a", title: "Alison", artist: "Slowdive", listenDate: utc(2025, 1, 1))
        let newer = makeItem(id: "b", title: "Alison", artist: "Slowdive", listenDate: utc(2026, 1, 1))
        let index = ArchiveRecordIndex(items: [older, newer])

        // when
        let found = index.existing(ArchiveRecordKey(kind: .track, title: "Alison", artist: "Slowdive"))

        // then
        #expect(found == newer)
    }

    @Test func 수정중인기록만같을때_그기록을빼고찾으면_없는지() {
        // given
        let saved = makeItem(id: "a", title: "Alison", artist: "Slowdive")
        let index = ArchiveRecordIndex(items: [saved])

        // when
        let found = index.existing(ArchiveRecordKey(item: saved), excluding: saved.id)

        // then
        #expect(found == nil)
    }
}

@MainActor
struct FetchArchiveRecordIndexUseCaseTests {
    @Test func 저장된기록이있을때_색인을불러오면_그기록을찾는지() async throws {
        // given
        let saved = makeItem(id: "a", title: "Alison", artist: "Slowdive")
        let useCase = FetchArchiveRecordIndexUseCaseImpl(repository: InMemoryArchiveRepository(items: [saved]))

        // when
        let index = try await useCase.execute()

        // then
        #expect(index.existing(ArchiveRecordKey(item: saved)) == saved)
    }

    @Test func 같은제목곡이다른앨범에만있을때_찾으면_없는지() {
        // given
        let saved = makeTrack(id: "a", album: "Souvlaki")
        let index = ArchiveRecordIndex(items: [saved])

        // when
        let found = index.existing(ArchiveRecordKey(kind: .track, title: "Alison", artist: "Slowdive", albumTitle: "Live at Roundhouse"))

        // then
        #expect(found == nil)
    }

    @Test func 앨범이름이대소문자와공백만다를때_찾으면_그기록인지() {
        // given
        let saved = makeTrack(id: "a", album: "Souvlaki")
        let index = ArchiveRecordIndex(items: [saved])

        // when
        let found = index.existing(ArchiveRecordKey(kind: .track, title: "Alison", artist: "Slowdive", albumTitle: " SOUV laki"))

        // then
        #expect(found == saved)
    }

    @Test func 앨범이름없는곡만있을때_앨범이름을넣어찾으면_없는지() {
        // given
        let index = ArchiveRecordIndex(items: [makeTrack(id: "a", album: nil)])

        // when
        let found = index.existing(ArchiveRecordKey(kind: .track, title: "Alison", artist: "Slowdive", albumTitle: "Souvlaki"))

        // then
        #expect(found == nil)
    }

    @Test func 앨범이름없는곡이있을때_앨범이름없이찾으면_그기록인지() {
        // given
        let saved = makeTrack(id: "a", album: "")
        let index = ArchiveRecordIndex(items: [saved])

        // when
        let found = index.existing(ArchiveRecordKey(kind: .track, title: "Alison", artist: "Slowdive"))

        // then
        #expect(found == saved)
    }

    @Test func 접미사붙은앨범에실린곡이있을때_접미사없는앨범이름으로찾으면_그기록인지() {
        // given
        let saved = makeTrack(id: "a", album: "Alison - Single")
        let index = ArchiveRecordIndex(items: [saved])

        // when
        let found = index.existing(ArchiveRecordKey(kind: .track, title: "Alison", artist: "Slowdive", albumTitle: "Alison"))

        // then
        #expect(found == saved)
    }

    private func makeTrack(id: String, album: String?) -> ArchiveItem {
        ArchiveItem(
            id: ArchiveItemID(id), kind: .track, title: "Alison", artist: "Slowdive",
            rating: 3, listenDate: utc(2026, 1, 1), albumTitle: album
        )
    }
}
