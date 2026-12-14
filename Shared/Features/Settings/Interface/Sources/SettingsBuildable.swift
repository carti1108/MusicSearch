import RIBs

@MainActor
public protocol SettingsBuildable: Buildable {
    func build(listener: any SettingsListener) -> any ViewableRouting
}
