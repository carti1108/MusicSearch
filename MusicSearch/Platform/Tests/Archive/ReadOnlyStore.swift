import Foundation
import IOSPlatform
import SharedArchiveData
import SwiftData

/// `records`를 담아 만든 저장소를 읽기 전용으로 다시 연 것. 저장하면 SwiftData가 오류를 낸다.
final class ReadOnlyStore {
    let container: ModelContainer
    private let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)

    init(records: [ArchiveItemRecordDTO] = []) async throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent("archive.store")
        let writable = ArchiveLocalDataSourceImpl(modelContainer: try ArchiveModelContainer.make(url: url))
        for record in records { try await writable.add(record) }
        container = try ModelContainer(
            for: Schema(versionedSchema: ArchiveSchemaV4.self),
            configurations: ModelConfiguration(url: url, allowsSave: false)
        )
    }

    deinit {
        try? FileManager.default.removeItem(at: folder)
    }
}
