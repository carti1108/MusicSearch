public struct FetchSmartFoldersUseCaseImpl: FetchSmartFoldersUseCase {
    private let repository: any ArchiveRepository
    private let grouping: ArchiveFolderGrouping

    public init(repository: any ArchiveRepository, calendar: any ArchiveCalendar) {
        self.repository = repository
        self.grouping = ArchiveFolderGrouping(calendar: calendar)
    }

    public func execute() async throws -> SmartFolders {
        let items = try await repository.fetchItems()
        return SmartFolders(
            releaseYear: grouping.grouped(items, keys: { $0.releaseDate.map { [grouping.year($0)] } ?? [] })
                .sorted { $0.key > $1.key }
                .map { FolderItem(title: "\($0.key)년 발매", subtitle: grouping.countText($0.count), type: .releaseYear($0.key)) },
            listenYear: grouping.grouped(items, keys: { [grouping.year($0.listenDate)] })
                .sorted { $0.key > $1.key }
                .map { FolderItem(title: "\($0.key)년 청취", subtitle: grouping.countText($0.count), type: .listenYear($0.key)) },
            genre: grouping.grouped(items, keys: \.genreIDs)
                .sorted { $0.key < $1.key }
                .map { FolderItem(title: $0.key, subtitle: grouping.countText($0.count), type: .genre(id: $0.key)) },
            rating: grouping.grouped(items, keys: { [Int($0.rating)] })
                .sorted { $0.key > $1.key }
                .map { FolderItem(title: grouping.stars($0.key), subtitle: grouping.countText($0.count), type: .rating($0.key)) },
            tag: ArchiveTag.counts(in: items)
                .map { FolderItem(title: $0.name, subtitle: grouping.countText($0.count), type: .tag($0.name)) }
        )
    }
}
