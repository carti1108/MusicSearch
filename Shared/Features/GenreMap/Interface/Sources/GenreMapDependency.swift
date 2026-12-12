import RIBs
import SharedGenreMapDomain

@MainActor
public protocol GenreMapDependency: Dependency {
    var fetchGenreMapSnapshotUseCase: any FetchGenreMapSnapshotUseCase { get }
}
