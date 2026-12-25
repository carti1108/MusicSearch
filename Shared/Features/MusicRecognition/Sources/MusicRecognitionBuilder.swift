import RIBs
import SharedFeatureMusicRecognitionInterface

public final class MusicRecognitionBuilder: Builder<any MusicRecognitionDependency>, MusicRecognitionBuildable {
    private let viewFactory: any MusicRecognitionViewFactory

    public init(dependency: any MusicRecognitionDependency, viewFactory: any MusicRecognitionViewFactory) {
        self.viewFactory = viewFactory
        super.init(dependency: dependency)
    }

    public func build(listener: any MusicRecognitionListener) -> any ViewableRouting {
        let view = viewFactory.makeMusicRecognitionView()
        let interactor = MusicRecognitionInteractor(
            presenter: view,
            musicRecognizer: dependency.musicRecognizer,
            searchCatalogUseCase: dependency.searchCatalogUseCase,
            fetchRecordIndexUseCase: dependency.fetchArchiveRecordIndexUseCase,
            sleeper: dependency.sleeper,
            listener: listener
        )
        return MusicRecognitionRouter(interactor: interactor, viewController: view)
    }
}
