import RIBs
import SharedCrateDomain
import SharedFeatureGenreCrateInterface

/// 크레이트 화면을 띄우는 대신 받은 리스너와 장르를 기록하고 빈 Router를 돌려준다. 부모 화면 테스트에서 쓴다.
@MainActor
public final class FakeGenreCrateBuilder: GenreCrateBuildable {
    public private(set) var listeners: [any GenreCrateListener] = []
    public private(set) var genres: [CrateGenre] = []
    public private(set) var excludedTracks: [Set<RecordedTrack>] = []
    public private(set) var routers: [ViewableRouter<Interactor, FakeGenreCrateViewControllable>] = []

    public init() {}

    public func build(listener: any GenreCrateListener, genre: CrateGenre, excluding recordedTracks: Set<RecordedTrack>) -> any ViewableRouting {
        listeners.append(listener)
        genres.append(genre)
        excludedTracks.append(recordedTracks)
        let router = ViewableRouter(interactor: Interactor(), viewController: FakeGenreCrateViewControllable())
        routers.append(router)
        return router
    }
}

/// `FakeGenreCrateBuilder`가 돌려주는 빈 화면.
@MainActor
public final class FakeGenreCrateViewControllable: ViewControllable {
    public init() {}
}
