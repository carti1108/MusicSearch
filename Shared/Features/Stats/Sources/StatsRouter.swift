import RIBs
import SharedFeatureStatsInterface

/// 자식 화면이 없다. 부모의 다시 세기 요청만 Interactor로 넘긴다.
final class StatsRouter: ViewableRouter<StatsInteractor, any StatsViewContract>, StatsRouting {
    override init(interactor: StatsInteractor, viewController: any StatsViewContract) {
        super.init(interactor: interactor, viewController: viewController)
    }

    func refresh() { interactor.refresh() }
}
