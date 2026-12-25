import SharedFeatureDiggingInterface

@MainActor
public final class FakeDiggingListener: DiggingListener {
    public private(set) var archiveChangeCount = 0
    public private(set) var crateChangeCount = 0
    public private(set) var crateRequestCount = 0
    public private(set) var closeCount = 0

    public init() {}

    public func didChangeArchive() { archiveChangeCount += 1 }
    public func didChangeCrate() { crateChangeCount += 1 }
    public func didRequestCrate() { crateRequestCount += 1 }
    public func didCloseDigging() { closeCount += 1 }
}
