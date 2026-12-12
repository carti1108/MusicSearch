import SharedFeatureGenreMapInterface
import SharedGenreMapDomain

@MainActor
public final class FakeGenreMapDependency: GenreMapDependency {
    public let fetchGenreMapSnapshotUseCase: any FetchGenreMapSnapshotUseCase

    public init(fetchGenreMapSnapshotUseCase: any FetchGenreMapSnapshotUseCase) {
        self.fetchGenreMapSnapshotUseCase = fetchGenreMapSnapshotUseCase
    }
}
