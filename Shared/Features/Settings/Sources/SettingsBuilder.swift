import RIBs
import SharedFeatureSettingsInterface

public final class SettingsBuilder: Builder<any SettingsDependency>, SettingsBuildable {
    private let viewFactory: any SettingsViewFactory

    public init(dependency: any SettingsDependency, viewFactory: any SettingsViewFactory) {
        self.viewFactory = viewFactory
        super.init(dependency: dependency)
    }

    public func build(listener: any SettingsListener) -> any ViewableRouting {
        let view = viewFactory.makeSettingsView()
        let interactor = SettingsInteractor(presenter: view, dependency: dependency, listener: listener)
        return SettingsRouter(interactor: interactor, viewController: view)
    }
}
