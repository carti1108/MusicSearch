import RIBs
import SharedCrateDomain
import SharedFeatureGenreCrateInterface

public final class GenreCrateBuilder: Builder<any GenreCrateDependency>, GenreCrateBuildable {
    private let viewFactory: any GenreCrateViewFactory

    public init(dependency: any GenreCrateDependency, viewFactory: any GenreCrateViewFactory) {
        self.viewFactory = viewFactory
        super.init(dependency: dependency)
    }

    public func build(listener: any GenreCrateListener, genre: CrateGenre, excluding recordedTracks: Set<RecordedTrack>) -> any ViewableRouting {
        let view = viewFactory.makeGenreCrateView()
        let interactor = GenreCrateInteractor(
            presenter: view,
            genre: genre,
            recordedTracks: recordedTracks,
            fetchGenreCrateUseCase: dependency.fetchGenreCrateUseCase,
            saveArchiveItemUseCase: dependency.saveArchiveItemUseCase,
            deleteArchiveItemUseCase: dependency.deleteArchiveItemUseCase,
            fetchArchiveRecordIndexUseCase: dependency.fetchArchiveRecordIndexUseCase,
            archiveCalendar: dependency.archiveCalendar,
            preview: GenreCratePreview(
                findPreviewURLUseCase: dependency.findPreviewURLUseCase, player: dependency.audioPreviewPlayer
            ),
            listener: listener
        )
        return ViewableRouter<GenreCrateInteractor, any GenreCrateViewContract>(interactor: interactor, viewController: view)
    }
}
