import SharedCrateDomain
import SharedCommonDomain

/// 정해 둔 결과를 돌려주는 가짜 저장소.
@MainActor
public final class FakeCrateRepository: CrateRepository {
    public var crateResult: Result<GenreCrate, BackendError>

    public init(crate: Result<GenreCrate, BackendError> = .failure(.unreachable)) {
        crateResult = crate
    }

    public func crate(genreID: String, app: MusicApp) async throws(BackendError) -> GenreCrate { try crateResult.get() }
}
