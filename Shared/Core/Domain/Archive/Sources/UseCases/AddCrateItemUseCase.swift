/// 디깅하다 고른 곡을 발견 경로와 함께 크레이트에 담는다(DIG-004, DIG-005-C).
@MainActor
public protocol AddCrateItemUseCase: AnyObject {
    /// 같은 곡이 이미 크레이트에 있으면 담지 않고, 처음 담은 항목을 그대로 돌려준다(DIG-004-H).
    func execute(_ track: CrateTrack, discoveryPath: DiscoveryPath) async throws -> CrateItem
}

@MainActor
public final class AddCrateItemUseCaseImpl: AddCrateItemUseCase {
    private let repository: any CrateRepository
    private let idGenerator: any ArchiveItemIDGenerator
    private let calendar: any ArchiveCalendar

    public init(repository: any CrateRepository, idGenerator: any ArchiveItemIDGenerator, calendar: any ArchiveCalendar) {
        self.repository = repository
        self.idGenerator = idGenerator
        self.calendar = calendar
    }

    public func execute(_ track: CrateTrack, discoveryPath: DiscoveryPath) async throws -> CrateItem {
        let key = ArchiveRecordKey(track: track)
        if let existing = try await repository.fetchItems().first(where: { ArchiveRecordKey(track: $0.track) == key }) {
            return existing
        }
        let item = CrateItem(
            id: CrateItemID(idGenerator.makeID().rawValue), track: track, discoveryPath: discoveryPath, addedAt: calendar.now()
        )
        try await repository.add(item)
        return item
    }
}
