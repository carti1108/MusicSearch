@MainActor
public final class SaveArchiveItemUseCaseImpl: SaveArchiveItemUseCase {
    private let repository: any ArchiveRepository
    private let idGenerator: any ArchiveItemIDGenerator
    private let calendar: any ArchiveCalendar

    public init(repository: any ArchiveRepository, idGenerator: any ArchiveItemIDGenerator, calendar: any ArchiveCalendar) {
        self.repository = repository
        self.idGenerator = idGenerator
        self.calendar = calendar
    }

    public func execute(_ draft: ArchiveItemDraft) async throws -> ArchiveItem {
        if let id = draft.editingID {
            let item = draft.item(id: id, calendar: calendar)
            try await repository.update(item)
            return item
        }
        let item = draft.item(id: idGenerator.makeID(), calendar: calendar)
        try await repository.add(item)
        return item
    }
}
