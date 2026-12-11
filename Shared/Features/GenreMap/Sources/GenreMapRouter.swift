import RIBs
import SharedCrateDomain
import SharedFeatureGenreCrateInterface
import SharedFeatureGenreMapInterface

@MainActor
protocol GenreMapCrateRouting: AnyObject {
    func routeToCrate(genre: CrateGenre, excluding recordedTracks: Set<RecordedTrack>)
    func routeAwayFromCrate()
}

/// 세부장르 크레이트 화면을 `crate` 슬롯에 붙이고 뗀다.
final class GenreMapRouter: ViewableRouter<GenreMapInteractor, any GenreMapViewContract>, GenreMapCrateRouting, GenreMapRouting {
    private let genreCrateBuilder: any GenreCrateBuildable
    private var crate: (any ViewableRouting)?

    init(interactor: GenreMapInteractor, viewController: any GenreMapViewContract, genreCrateBuilder: any GenreCrateBuildable) {
        self.genreCrateBuilder = genreCrateBuilder
        super.init(interactor: interactor, viewController: viewController)
        interactor.router = self
    }

    func refresh() { interactor.refresh() }

    func routeToCrate(genre: CrateGenre, excluding recordedTracks: Set<RecordedTrack>) {
        guard crate == nil else { return }
        let child = genreCrateBuilder.build(listener: interactor, genre: genre, excluding: recordedTracks)
        attachChild(child)
        viewController.show(child.viewControllable, in: .crate)
        crate = child
    }

    /// 사용자가 제스처로 이미 닫은 뒤에도 부른다. `hide`는 없는 화면이면 아무 일도 하지 않는다.
    func routeAwayFromCrate() {
        guard let child = crate else { return }
        detachChild(child)
        viewController.hide(child.viewControllable)
        crate = nil
    }
}
