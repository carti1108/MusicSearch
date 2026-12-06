import RIBs
import SharedFeatureGenreCrateInterface
import SharedGenreMapDomain

/// 자식 크레이트 화면의 Builder는 조립 모듈이 만들어 준다. 이 화면은 크레이트 화면의 Interface만 안다.
@MainActor
public protocol GenreMapDependency: Dependency {
    var fetchGenreMapSnapshotUseCase: any FetchGenreMapSnapshotUseCase { get }
    var genreCrateBuilder: any GenreCrateBuildable { get }
}
