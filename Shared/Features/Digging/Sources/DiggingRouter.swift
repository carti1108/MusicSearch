import RIBs
import SharedFeatureDiggingInterface

final class DiggingRouter: ViewableRouter<DiggingInteractor, any DiggingViewContract>, DiggingRouting {
    func refresh() { interactor.refresh() }
    func stopPreview() { interactor.stopPreview() }
}
