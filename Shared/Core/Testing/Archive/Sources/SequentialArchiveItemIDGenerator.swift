import SharedArchiveDomain

/// `id-1`, `id-2` 순으로 ID를 만든다.
@MainActor
public final class SequentialArchiveItemIDGenerator: ArchiveItemIDGenerator {
    private var count = 0

    public init() {}

    public func makeID() -> ArchiveItemID {
        count += 1
        return ArchiveItemID("id-\(count)")
    }
}
