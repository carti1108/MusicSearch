import SharedArchiveDomain
import SharedFeatureArchiveInterface

@MainActor
public final class FakeArchiveListener: ArchiveListener {
    public enum Event: Equatable, Sendable {
        case add
        case search
        case folders
        case crate
        case item(ArchiveItemID)
    }

    public private(set) var events: [Event] = []

    public init() {}

    public func didTapAdd() { events.append(.add) }
    public func didTapSearch() { events.append(.search) }
    public func didTapFolders() { events.append(.folders) }
    public func didRequestCrate() { events.append(.crate) }
    public func didSelectItem(_ item: ArchiveItem) { events.append(.item(item.id)) }
}
