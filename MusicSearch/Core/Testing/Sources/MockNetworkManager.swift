import Foundation
import NetworkLayer

public final class MockNetworkManager: NetworkRequesting, @unchecked Sendable {
    public var errorToThrow: Error?
    public var responseToReturn: Any?
    public private(set) var requestCount: Int = 0
    public private(set) var lastEndpoint: (any Requestable)?
    public var delay: Duration?
    
    public init(errorToThrow: Error? = nil, responseToReturn: Any? = nil) {
        self.errorToThrow = errorToThrow
        self.responseToReturn = responseToReturn
    }
    
    public func perform<T: Decodable, E: Requestable>(with endpoint: E, as type: T.Type) async throws -> T {
        self.requestCount += 1
        self.lastEndpoint = endpoint
        if let delay {
            try await Task.sleep(for: delay)
        }
        if let error = errorToThrow {
            throw error
        }
        if let response = responseToReturn as? T {
            return response
        }
        fatalError("MockNetworkManager: Not implemented for this type")
    }
}
