import Foundation
import IOSPlatform
import SharedArchiveDomain
import SharedCommonDomain
import SwiftData
import Testing

/// 기존 SwiftData 저장소(V1, 피벗 전 `SDArchivedTrack`)와 V2를 지금 스키마(V3)로 옮긴다(#43, ARC-022).
final class ArchiveMigrationTests {
    private let storeURL = FileManager.default.temporaryDirectory
        .appendingPathComponent(UUID().uuidString)
        .appendingPathComponent("archive.store")

    deinit {
        try? FileManager.default.removeItem(at: storeURL.deletingLastPathComponent())
    }

    @Test func V1기록이있을때_지금스키마로열면_곡항목으로손실없이읽는지() async throws {
        // given
        try FileManager.default.createDirectory(at: storeURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let id = UUID()
        try writeV1Record(id: id)

        // when
        let repository = ArchiveRepositoryImpl(modelContainer: try ArchiveModelContainer.make(url: storeURL))
        let items = try await repository.fetchItems()

        // then
        #expect(items == [
            ArchiveItem(
                id: ArchiveItemID(id.uuidString),
                kind: .track,
                title: "Alison",
                artist: "Slowdive",
                genreIDs: ["shoegaze"],
                rating: 4.0,
                memo: "좋음",
                listenDate: Timestamp(secondsSince1970: 1_775_000_000),
                releaseDate: Timestamp(secondsSince1970: 738_000_000),
                platformIDs: ["spotify": "abc"],
                coverImage: [9, 8],
                label: "Creation",
                albumTitle: "Souvlaki",
                distributor: "Sony",
                albumType: "album",
                checkIDs: [.intro, .untilOneMinute]
            ),
        ])
    }

    @Test func V2기록에곡전개값이있을때_지금스키마로열면_기본체크항목으로옮기는지() async throws {
        // given
        try FileManager.default.createDirectory(at: storeURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let checked = UUID()
        let unchecked = UUID()
        try writeV2Records([(checked, true, false, true), (unchecked, false, false, false)])

        // when
        let repository = ArchiveRepositoryImpl(modelContainer: try ArchiveModelContainer.make(url: storeURL))
        let items = try await repository.fetchItems()

        // then
        #expect(items.first { $0.id.rawValue == checked.uuidString }?.checkIDs == [.intro, .untilEnd])
        #expect(items.first { $0.id.rawValue == unchecked.uuidString }?.checkIDs == [])
    }

    private func writeV2Records(_ records: [(id: UUID, intro: Bool, middle: Bool, end: Bool)]) throws {
        let container = try ModelContainer(
            for: Schema(versionedSchema: ArchiveSchemaV2.self),
            configurations: ModelConfiguration(url: storeURL)
        )
        let context = ModelContext(container)
        for record in records {
            let track = ArchiveSchemaV2.SDArchivedTrack(
                id: record.id, title: "t", artist: "a", label: "", listenDate: Date(timeIntervalSince1970: 0), rating: 3
            )
            track.isIntroGood = record.intro
            track.isGoodUntilMiddle = record.middle
            track.isGoodUntilEnd = record.end
            context.insert(track)
        }
        try context.save()
    }

    private func writeV1Record(id: UUID) throws {
        let container = try ModelContainer(
            for: Schema(versionedSchema: ArchiveSchemaV1.self),
            configurations: ModelConfiguration(url: storeURL)
        )
        let context = ModelContext(container)
        context.insert(ArchiveSchemaV1.SDArchivedTrack(
            id: id,
            platformIDs: ["spotify": "abc"],
            coverImageData: Data([9, 8]),
            title: "Alison",
            artist: "Slowdive",
            genres: ["shoegaze"],
            label: "Creation",
            releaseDate: Date(timeIntervalSince1970: 738_000_000),
            listenDate: Date(timeIntervalSince1970: 1_775_000_000),
            rating: 4.0,
            memo: "좋음",
            albumTitle: "Souvlaki",
            distributor: "Sony",
            albumType: "album",
            isIntroGood: true,
            isGoodUntilMiddle: true,
            isGoodUntilEnd: false
        ))
        try context.save()
    }
}
