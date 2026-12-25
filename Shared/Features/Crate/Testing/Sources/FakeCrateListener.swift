import SharedArchiveDomain
import SharedFeatureCrateInterface

@MainActor
public final class FakeCrateListener: CrateListener {
    public private(set) var diggingItems: [CrateItem] = []
    public private(set) var recordingItems: [CrateItem] = []
    public private(set) var crateChangeCount = 0
    public private(set) var closeCount = 0

    public init() {}

    public func didRequestDigging(from item: CrateItem) { diggingItems.append(item) }
    public func didRequestRecording(_ item: CrateItem) { recordingItems.append(item) }
    public func didChangeCrate() { crateChangeCount += 1 }
    public func didCloseCrate() { closeCount += 1 }
}
