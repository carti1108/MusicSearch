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
        let index = ArchiveRecordIndex(items: try await repository.fetchItems())
        let key = ArchiveRecordKey(kind: draft.kind, title: draft.title, artist: draft.artist, albumTitle: draft.albumTitle)
        if let existing = index.existing(key, excluding: draft.editingID) {
            throw ArchiveSaveError.duplicate(existing)
        }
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
