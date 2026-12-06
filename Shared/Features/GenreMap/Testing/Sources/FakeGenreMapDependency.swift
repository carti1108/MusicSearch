import SharedFeatureGenreCrateInterface
import SharedFeatureGenreMapInterface
import SharedGenreMapDomain

@MainActor
public final class FakeGenreMapDependency: GenreMapDependency {
    public let fetchGenreMapSnapshotUseCase: any FetchGenreMapSnapshotUseCase
    public let genreCrateBuilder: any GenreCrateBuildable

    public init(fetchGenreMapSnapshotUseCase: any FetchGenreMapSnapshotUseCase, genreCrateBuilder: any GenreCrateBuildable) {
        self.fetchGenreMapSnapshotUseCase = fetchGenreMapSnapshotUseCase
        self.genreCrateBuilder = genreCrateBuilder
    }
}
