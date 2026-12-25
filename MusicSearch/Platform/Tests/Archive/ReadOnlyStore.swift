import Foundation
import IOSPlatform
import SwiftData

/// 이미 만들어 둔 빈 저장소를 읽기 전용으로 다시 연 것. 저장하면 SwiftData가 오류를 낸다.
final class ReadOnlyStore {
    let container: ModelContainer
    private let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)

    init() throws {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent("archive.store")
        _ = try ArchiveModelContainer.make(url: url)
        container = try ModelContainer(
            for: Schema(versionedSchema: ArchiveSchemaV4.self),
            configurations: ModelConfiguration(url: url, allowsSave: false)
        )
    }

    deinit {
        try? FileManager.default.removeItem(at: folder)
    }
}
