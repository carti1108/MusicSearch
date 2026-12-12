import Foundation
@testable import MSDomain

public final class MockMusicAuthService: MusicAuthService, @unchecked Sendable {
    public var getAccessTokenResult: String?
    public var getValidAccessTokenResult: String?
    public var getValidAccessTokenError: Error?
    public var authorizeError: Error?
    public var disconnectCalled = false

    public init() {}

    public func getAccessToken() -> String? {
        return self.getAccessTokenResult
    }

    public func getValidAccessToken() async throws -> String {
        if let error = self.getValidAccessTokenError {
            throw error
        }
        if let token = self.getValidAccessTokenResult {
            return token
        }
        if let token = self.getAccessTokenResult {
            return token
        }
        throw URLError(.userAuthenticationRequired)
    }

    public func authorize() async throws {
        if let error = self.authorizeError {
            throw error
        }
    }

    public func disconnect() {
        self.disconnectCalled = true
    }
}
