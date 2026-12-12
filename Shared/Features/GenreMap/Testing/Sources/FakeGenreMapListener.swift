import SharedArchiveDomain
import SharedFeatureGenreMapInterface

@MainActor
public final class FakeGenreMapListener: GenreMapListener {
    public private(set) var editRequestedItems: [ArchiveItem] = []

    public init() {}

    public func didRequestEditArchiveItem(_ item: ArchiveItem) { editRequestedItems.append(item) }
}
