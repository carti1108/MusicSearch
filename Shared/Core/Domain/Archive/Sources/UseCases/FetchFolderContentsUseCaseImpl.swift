public struct FetchFolderContentsUseCaseImpl: FetchFolderContentsUseCase {
    private let repository: any ArchiveRepository
    private let grouping: ArchiveFolderGrouping

    public init(repository: any ArchiveRepository, calendar: any ArchiveCalendar) {
        self.repository = repository
        self.grouping = ArchiveFolderGrouping(calendar: calendar)
    }

    public func execute(folder: FolderType) async throws -> FolderContents {
        let items = try await repository.fetchItems()
        return switch folder {
        case .releaseYear(let year):
            FolderContents(folders: grouping.monthFolders(items, year: year, date: \.releaseDate) { .releaseMonth(year: year, month: $0) })
        case .listenYear(let year):
            FolderContents(folders: grouping.monthFolders(items, year: year, date: { $0.listenDate }) { .listenMonth(year: year, month: $0) })
        case .releaseMonth(let year, let month):
            FolderContents(folders: grouping.weekFolders(items, year: year, month: month, date: \.releaseDate) {
                .releaseWeek(year: year, month: month, week: $0)
            })
        case .listenMonth(let year, let month):
            FolderContents(folders: grouping.weekFolders(items, year: year, month: month, date: { $0.listenDate }) {
                .listenWeek(year: year, month: month, week: $0)
            })
        case .releaseWeek(let year, let month, let week):
            FolderContents(items: items.filter { grouping.matches($0.releaseDate, year: year, month: month, week: week) })
        case .listenWeek(let year, let month, let week):
            FolderContents(items: items.filter { grouping.matches($0.listenDate, year: year, month: month, week: week) })
        case .genre(let id):
            FolderContents(items: items.filter { $0.genreIDs.contains(id) })
        case .rating(let value):
            FolderContents(items: items.filter { Int($0.rating) == value })
        case .tag(let name):
            FolderContents(items: items.filter { $0.tags.contains { ArchiveTag.isSame($0, name) } })
        case .artist(let key):
            FolderContents(items: ArchiveOverview(items: items.filter { ArtistName.keys(of: $0).contains(key) }).items)
        }
    }
}
