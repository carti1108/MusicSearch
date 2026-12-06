import SharedCrateDomain
import SharedCommonDomain

/// 정해 둔 결과를 돌려주고 마지막 요청을 기록하는 가짜 저장소.
@MainActor
public final class FakeCrateRepository: CrateRepository {
    public var crateResult: Result<GenreCrate, BackendError>
    public private(set) var lastRequest: (genreID: String, app: MusicApp)?
    public private(set) var requestCount = 0

    public init(crate: Result<GenreCrate, BackendError> = .failure(.unreachable)) {
        crateResult = crate
    }

    public func crate(genreID: String, app: MusicApp) async throws(BackendError) -> GenreCrate {
        lastRequest = (genreID, app)
        requestCount += 1
        return try crateResult.get()
    }
}
