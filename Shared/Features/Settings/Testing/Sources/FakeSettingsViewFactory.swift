import SharedFeatureSettingsInterface

@MainActor
public final class FakeSettingsViewFactory: SettingsViewFactory {
    public private(set) var views: [FakeSettingsView] = []

    public init() {}

    public func makeSettingsView() -> any SettingsViewContract {
        let view = FakeSettingsView()
        views.append(view)
        return view
    }
}
