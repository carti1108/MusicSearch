import RIBs
import SharedFeatureCrateInterface

final class CrateRouter: ViewableRouter<CrateInteractor, any CrateViewContract>, CrateRouting {
    func refresh() { interactor.refresh() }
    func stopPreview() { interactor.stopPreview() }
}
