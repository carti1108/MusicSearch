import RIBs
import SharedFeatureMyChecklistInterface

public final class MyChecklistBuilder: Builder<any MyChecklistDependency>, MyChecklistBuildable {
    private let viewFactory: any MyChecklistViewFactory

    public init(dependency: any MyChecklistDependency, viewFactory: any MyChecklistViewFactory) {
        self.viewFactory = viewFactory
        super.init(dependency: dependency)
    }

    public func build(listener: any MyChecklistListener) -> any ViewableRouting {
        let view = viewFactory.makeMyChecklistView()
        let interactor = MyChecklistInteractor(presenter: view, dependency: dependency, listener: listener)
        return MyChecklistRouter(interactor: interactor, viewController: view)
    }
}
