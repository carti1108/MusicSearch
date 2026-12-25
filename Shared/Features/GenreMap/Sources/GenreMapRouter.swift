import RIBs
import SharedFeatureGenreMapInterface

/// 자식 화면이 없다. 부모의 요청만 Interactor로 넘긴다.
final class GenreMapRouter: ViewableRouter<GenreMapInteractor, any GenreMapViewContract>, GenreMapRouting {
    override init(interactor: GenreMapInteractor, viewController: any GenreMapViewContract) {
        super.init(interactor: interactor, viewController: viewController)
    }

    func refresh() { interactor.refresh() }
    func dismissSheet() { interactor.dismissSheet() }
}
