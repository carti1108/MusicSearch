import SharedCommonDomain
import SharedNetworkInfrastructure
import SharedSearchData

/// iTunes Search API 호출. 전송 구현은 `https://itunes.apple.com`을 서버 주소로 붙인다.
///
/// 요청 한도와 캐시를 이 인스턴스가 들고 있다. 미리듣기(COM-009-H)와 디깅(DIG-006)이 한도를 같이 쓰도록 앱에 하나만 만든다.
@MainActor
public final class ITunesRemoteDataSourceImpl: ITunesRemoteDataSource {
    private static let unsupportedRegionStatus = 400
    /// 한도를 넘으면 403이 온다고 알려져 있다(Apple 문서에는 응답 코드가 없다). 429도 같은 뜻으로 본다.
    private static let rateLimitedStatuses = [403, 429]
    /// Apple이 안내하는 한도는 IP마다 분당 약 20회다.
    private static let requestLimit = 20
    private static let requestWindow: Duration = .seconds(60)
    private static let cacheCapacity = 100

    private let transport: any HTTPTransport
    private let limiter: RequestLimiter
    private var cache = ITunesResponseCache(capacity: cacheCapacity)

    public init(
        transport: any HTTPTransport,
        sleeper: any Sleeper,
        now: @escaping @MainActor () -> ContinuousClock.Instant = { .now }
    ) {
        self.transport = transport
        limiter = RequestLimiter(limit: Self.requestLimit, window: Self.requestWindow, sleeper: sleeper, now: now)
    }

    public func search(term: String, entity: ITunesEntity, limit: Int, country: String) async throws(ITunesRemoteError) -> ITunesBody {
        try await fetch("/search?term=\(percentEncoded(term))&entity=\(entity.rawValue)&limit=\(limit)&country=\(country)")
    }

    public func lookup(id: String, entity: ITunesEntity, limit: Int, country: String) async throws(ITunesRemoteError) -> ITunesBody {
        try await fetch("/lookup?id=\(percentEncoded(id))&entity=\(entity.rawValue)&limit=\(limit)&country=\(country)")
    }

    /// 받아 둔 응답이 있으면 한도를 쓰지 않는다. 실패는 담아 두지 않는다.
    private func fetch(_ path: String) async throws(ITunesRemoteError) -> ITunesBody {
        if let cached = cache.body(for: path) { return cached }
        do {
            try await limiter.waitForTurn()
        } catch {
            throw .cancelled
        }
        let body = try await request(path)
        cache.insert(body, for: path)
        return body
    }

    private func request(_ path: String) async throws(ITunesRemoteError) -> ITunesBody {
        let response: HTTPResponse
        do {
            response = try await transport.send(HTTPRequest(method: .get, path: path))
        } catch {
            switch error {
            case .cancelled: throw ITunesRemoteError.cancelled
            case .unreachable: throw ITunesRemoteError.unreachable
            }
        }
        if response.status == Self.unsupportedRegionStatus { throw ITunesRemoteError.unsupportedRegion }
        if Self.rateLimitedStatuses.contains(response.status) { throw ITunesRemoteError.rateLimited }
        guard (200..<300).contains(response.status) else { throw ITunesRemoteError.badStatus }
        guard let body = JSONCoding.decode(ITunesBody.self, from: response.body) else {
            throw ITunesRemoteError.malformedResponse
        }
        return body
    }
}
