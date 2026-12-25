import SharedArchiveDomain
import SharedFeatureGenreMapInterface

@MainActor
public final class FakeGenreMapListener: GenreMapListener {
    public private(set) var editRequestedItems: [ArchiveItem] = []
    public private(set) var diggingGenreNames: [String] = []

    public init() {}

    public func didRequestEditArchiveItem(_ item: ArchiveItem) { editRequestedItems.append(item) }
    public func didRequestDigging(inGenre genreName: String) { diggingGenreNames.append(genreName) }
}
