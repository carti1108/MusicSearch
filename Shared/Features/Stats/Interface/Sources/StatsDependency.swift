import RIBs
import SharedArchiveDomain

@MainActor
public protocol StatsDependency: Dependency {
    var fetchArtistStatsUseCase: any FetchArtistStatsUseCase { get }
}
