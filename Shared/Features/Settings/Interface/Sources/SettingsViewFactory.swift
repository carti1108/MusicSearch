@MainActor
public protocol SettingsViewFactory: AnyObject {
    func makeSettingsView() -> any SettingsViewContract
}
