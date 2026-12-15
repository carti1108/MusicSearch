import SharedArchiveDomain
import SharedFeatureStatsInterface

@MainActor
public final class FakeStatsDependency: StatsDependency {
    public let fetchArtistStatsUseCase: any FetchArtistStatsUseCase

    public init(fetchArtistStatsUseCase: any FetchArtistStatsUseCase) {
        self.fetchArtistStatsUseCase = fetchArtistStatsUseCase
    }
}
