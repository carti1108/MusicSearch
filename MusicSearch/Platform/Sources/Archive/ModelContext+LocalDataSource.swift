import Foundation
import os
import SharedArchiveData
import SwiftData

private let logger = Logger(subsystem: "MusicSearch", category: "LocalDataSource")

/// SwiftData 오류를 저장소 계약의 오류로 바꾼다. 계약에는 원인이 남지 않으므로 여기서 기록한다.
extension ModelContext {
    func fetchRecords<Record: PersistentModel>(_ descriptor: FetchDescriptor<Record>) throws(LocalDataSourceError) -> [Record] {
        do {
            return try fetch(descriptor)
        } catch {
            logger.error("저장소를 읽지 못했습니다: \(error.localizedDescription, privacy: .public)")
            throw .storageFailed
        }
    }

    /// 저장하지 못하면 바꾼 내용을 되돌린다. 남겨 두면 다음 조회에 섞이고, 다음 저장 때 함께 저장된다.
    func saveRecords() throws(LocalDataSourceError) {
        do {
            try save()
        } catch {
            rollback()
            logger.error("저장소에 쓰지 못했습니다: \(error.localizedDescription, privacy: .public)")
            throw .storageFailed
        }
    }
}

extension UUID {
    /// iOS 저장소의 ID는 UUID다(ARC-003). UUID로 읽을 수 없는 ID는 저장하지 않는다.
    init(recordID: String) throws(LocalDataSourceError) {
        guard let uuid = UUID(uuidString: recordID) else { throw .invalidID(recordID) }
        self = uuid
    }
}
