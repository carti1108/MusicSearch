import RIBs
import SharedFeatureArchiveFolderDetailInterface

final class ArchiveFolderDetailRouter:
    ViewableRouter<ArchiveFolderDetailInteractor, any ArchiveFolderDetailViewContract>, ArchiveFolderDetailRouting
{
    func refresh() { interactor.refresh() }
}
