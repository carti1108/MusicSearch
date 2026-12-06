import RIBs
import SharedCrateDomain
import SharedFeatureGenreCrateInterface

public final class GenreCrateBuilder: Builder<any GenreCrateDependency>, GenreCrateBuildable {
    private let viewFactory: any GenreCrateViewFactory

    public init(dependency: any GenreCrateDependency, viewFactory: any GenreCrateViewFactory) {
        self.viewFactory = viewFactory
        super.init(dependency: dependency)
    }

    public func build(listener: any GenreCrateListener, genre: CrateGenre) -> any ViewableRouting {
        let view = viewFactory.makeGenreCrateView()
        let interactor = GenreCrateInteractor(
            presenter: view,
            genre: genre,
            fetchGenreCrateUseCase: dependency.fetchGenreCrateUseCase,
            listener: listener
        )
        return ViewableRouter<GenreCrateInteractor, any GenreCrateViewContract>(interactor: interactor, viewController: view)
    }
}
