/// 많이 들은 아티스트 통계를 센다(ARC-024).
public protocol FetchArtistStatsUseCase: Sendable {
    func execute() async throws -> ArtistStats
}

public struct FetchArtistStatsUseCaseImpl: FetchArtistStatsUseCase {
    private let repository: any ArchiveRepository

    public init(repository: any ArchiveRepository) {
        self.repository = repository
    }

    public func execute() async throws -> ArtistStats {
        ArtistStats(items: try await repository.fetchItems())
    }
}
