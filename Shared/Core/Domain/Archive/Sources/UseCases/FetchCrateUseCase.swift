/// 크레이트의 곡을 최근에 담은 순으로 불러온다. 이미 아카이브에 있는 곡은 `isRecorded`로 알린다(DIG-004-I).
public protocol FetchCrateUseCase: Sendable {
    func execute() async throws -> [CrateEntry]
}

public struct FetchCrateUseCaseImpl: FetchCrateUseCase {
    private let crateRepository: any CrateRepository
    private let archiveRepository: any ArchiveRepository

    public init(crateRepository: any CrateRepository, archiveRepository: any ArchiveRepository) {
        self.crateRepository = crateRepository
        self.archiveRepository = archiveRepository
    }

    public func execute() async throws -> [CrateEntry] {
        let records = ArchiveRecordIndex(items: try await archiveRepository.fetchItems())
        return try await crateRepository.fetchItems()
            .sorted { $0.addedAt > $1.addedAt }
            .map { CrateEntry(item: $0, isRecorded: records.existing(ArchiveRecordKey(track: $0.track)) != nil) }
    }
}
