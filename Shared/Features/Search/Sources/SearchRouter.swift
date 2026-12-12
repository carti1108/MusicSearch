import RIBs
import SharedFeatureSearchInterface

final class SearchRouter: ViewableRouter<SearchInteractor, any SearchViewContract>, SearchRouting {
    func refresh() { interactor.refresh() }
}
