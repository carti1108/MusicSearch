import SharedCommonDomain
import SharedGenreMapDomain

/// 정해 둔 결과를 돌려주는 가짜 저장소.
@MainActor
public final class FakeGenreMapRepository: GenreMapRepository {
    public var genreMapResult: Result<[GenreMapNode], BackendError>

    public init(genreMap: Result<[GenreMapNode], BackendError> = .success([])) {
        genreMapResult = genreMap
    }

    public func genreMap() async throws(BackendError) -> [GenreMapNode] { try genreMapResult.get() }
}
