import SharedArchiveDomain
import SharedFeatureStatsInterface

@MainActor
public final class FakeStatsListener: StatsListener {
    public private(set) var selectedFolders: [FolderItem] = []
    public private(set) var goToArchiveCount = 0

    public init() {}

    public func didSelectArtistFolder(_ folder: FolderItem) { selectedFolders.append(folder) }

    public func didTapGoToArchive() { goToArchiveCount += 1 }
}
