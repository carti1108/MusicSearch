import SharedFeatureSettingsInterface

@MainActor
public final class FakeSettingsListener: SettingsListener {
    public private(set) var checklistTapCount = 0

    public init() {}

    public func didTapMyChecklist() { checklistTapCount += 1 }
}
