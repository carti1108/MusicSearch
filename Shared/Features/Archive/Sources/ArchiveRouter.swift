import RIBs
import SharedFeatureArchiveInterface

final class ArchiveRouter: ViewableRouter<ArchiveInteractor, any ArchiveViewContract>, ArchiveRouting {
    func refresh() { interactor.refresh() }

    func applyGenreFilter(_ genreID: String) { interactor.applyGenreFilter(genreID) }
}
