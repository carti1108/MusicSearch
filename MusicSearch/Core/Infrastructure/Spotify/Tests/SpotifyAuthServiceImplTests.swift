import Testing
import Foundation
@testable import MSInfrastructure
@testable import MSDomain
import MSUtil
import MSTesting

@Suite(.serialized)
struct SpotifyAuthServiceImplTests {
    @Test("웹 인증 및 토큰 교환 성공 시 액세스 및 리프레시 토큰이 정상 저장되는가")
    func testAuthorizeSuccess() async throws {
        // Given
        let tokenResponse = SpotifyTokenResponse(
            access_token: "mock-access-token",
            token_type: "Bearer",
            expires_in: 3600,
            refresh_token: "mock-refresh-token"
        )
        let mockNetwork = MockNetworkManager(responseToReturn: tokenResponse)
        let mockKeychain = MockKeychainService()
        let mockStorage = MockKeyValueStorageService()
        let mockPresenter = MockWebAuthenticationPresenter(
            resultToReturn: .success(URL(string: "musicsearch://callback?code=mock_code")!)
        )
        let sut = SpotifyAuthServiceImpl(
            networkManager: mockNetwork,
            keychainService: mockKeychain,
            webAuthPresenter: mockPresenter,
            keyValueStorage: mockStorage
        )
        
        // When
        try await sut.authorize()
        
        // Then
        #expect(mockKeychain.read(forKey: "SpotifyAccessToken") == "mock-access-token")
        #expect(mockKeychain.read(forKey: "SpotifyRefreshToken") == "mock-refresh-token")
        #expect(mockStorage.object(forKey: "SpotifyTokenExpiry") != nil)
    }

    @Test("유효한 access token이 있으면 getValidAccessToken이 바로 반환하는가")
    func testGetValidAccessTokenWithValidToken() async throws {
        // Given
        let mockNetwork = MockNetworkManager()
        let mockKeychain = MockKeychainService(storage: ["SpotifyAccessToken": "valid-token"])
        let mockStorage = MockKeyValueStorageService(storage: [
            "SpotifyTokenExpiry": Date().addingTimeInterval(3600) // 1시간 후 만료
        ])
        let sut = SpotifyAuthServiceImpl(
            networkManager: mockNetwork,
            keychainService: mockKeychain,
            keyValueStorage: mockStorage
        )

        // When
        let token = try await sut.getValidAccessToken()

        // Then
        #expect(token == "valid-token")
        #expect(mockNetwork.requestCount == 0) // 네트워크 요청 없음
    }

    @Test("만료된 access token → refresh token으로 자동 갱신")
    func testGetValidAccessTokenRefreshesExpiredToken() async throws {
        // Given
        let refreshResponse = SpotifyTokenResponse(
            access_token: "refreshed-token",
            token_type: "Bearer",
            expires_in: 3600,
            refresh_token: "new-refresh-token"
        )
        let mockNetwork = MockNetworkManager(responseToReturn: refreshResponse)
        let mockKeychain = MockKeychainService(storage: [
            "SpotifyAccessToken": "expired-token",
            "SpotifyRefreshToken": "old-refresh-token"
        ])
        let mockStorage = MockKeyValueStorageService(storage: [
            "SpotifyTokenExpiry": Date().addingTimeInterval(-100) // 이미 만료
        ])
        let sut = SpotifyAuthServiceImpl(
            networkManager: mockNetwork,
            keychainService: mockKeychain,
            keyValueStorage: mockStorage
        )

        // When
        let token = try await sut.getValidAccessToken()

        // Then
        #expect(token == "refreshed-token")
        #expect(mockKeychain.read(forKey: "SpotifyAccessToken") == "refreshed-token")
        #expect(mockKeychain.read(forKey: "SpotifyRefreshToken") == "new-refresh-token")
        #expect(mockNetwork.requestCount == 1)
    }

    @Test("access token이 없으면 getValidAccessToken이 에러를 던지는가")
    func testGetValidAccessTokenFailsWithoutToken() async {
        // Given
        let mockNetwork = MockNetworkManager()
        let mockKeychain = MockKeychainService()
        let sut = SpotifyAuthServiceImpl(networkManager: mockNetwork, keychainService: mockKeychain)

        // When & Then
        await #expect(throws: URLError.self) {
            _ = try await sut.getValidAccessToken()
        }
    }

    @Test("refresh token이 없으면 갱신 시도 시 에러를 던지는가")
    func testGetValidAccessTokenFailsWithoutRefreshToken() async {
        // Given
        let mockNetwork = MockNetworkManager()
        let mockKeychain = MockKeychainService(storage: [
            "SpotifyAccessToken": "expired-token"
            // refresh token 없음
        ])
        let mockStorage = MockKeyValueStorageService(storage: [
            "SpotifyTokenExpiry": Date().addingTimeInterval(-100) // 만료됨
        ])
        let sut = SpotifyAuthServiceImpl(
            networkManager: mockNetwork,
            keychainService: mockKeychain,
            keyValueStorage: mockStorage
        )

        // When & Then
        await #expect(throws: URLError.self) {
            _ = try await sut.getValidAccessToken()
        }
    }
}
