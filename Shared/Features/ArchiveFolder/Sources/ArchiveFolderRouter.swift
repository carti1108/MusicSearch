import RIBs
import SharedFeatureArchiveFolderInterface

final class ArchiveFolderRouter: ViewableRouter<ArchiveFolderInteractor, any ArchiveFolderViewContract>, ArchiveFolderRouting {
    func refresh() { interactor.refresh() }
}
