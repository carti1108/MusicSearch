import SharedFeatureMyChecklistInterface

@MainActor
public final class FakeMyChecklistListener: MyChecklistListener {
    public private(set) var closeCount = 0

    public init() {}

    public func didCloseMyChecklist() { closeCount += 1 }
}
