import SharedNetworkInfrastructure
import SharedSearchData

/// iTunes Search API 호출. 전송 구현은 `https://itunes.apple.com`을 서버 주소로 붙인다.
@MainActor
public final class ITunesRemoteDataSourceImpl: ITunesRemoteDataSource {
    private static let unsupportedRegionStatus = 400

    private let transport: any HTTPTransport

    public init(transport: any HTTPTransport) {
        self.transport = transport
    }

    public func search(term: String, entity: ITunesEntity, limit: Int, country: String) async throws(ITunesRemoteError) -> ITunesBody {
        try await fetch("/search?term=\(percentEncoded(term))&entity=\(entity.rawValue)&limit=\(limit)&country=\(country)")
    }

    public func lookup(id: String, entity: ITunesEntity, limit: Int, country: String) async throws(ITunesRemoteError) -> ITunesBody {
        try await fetch("/lookup?id=\(percentEncoded(id))&entity=\(entity.rawValue)&limit=\(limit)&country=\(country)")
    }

    private func fetch(_ path: String) async throws(ITunesRemoteError) -> ITunesBody {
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
        guard (200..<300).contains(response.status) else { throw ITunesRemoteError.badStatus }
        guard let body = JSONCoding.decode(ITunesBody.self, from: response.body) else {
            throw ITunesRemoteError.malformedResponse
        }
        return body
    }
}
