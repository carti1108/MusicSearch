import SharedArchiveDomain

@MainActor
public final class StubArchiveDisplayPreference: ArchiveDisplayPreference {
    public private(set) var storedMode: ArchiveDisplayMode?

    public init(storedMode: ArchiveDisplayMode? = nil) {
        self.storedMode = storedMode
    }

    public func store(_ mode: ArchiveDisplayMode) {
        storedMode = mode
    }
}
