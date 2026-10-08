import Testing
import Foundation
@testable import MSInfrastructure
@testable import MSDomain
import MSUtil
import MSTesting

@Suite(.serialized)
struct SpotifyAuthServiceImplTests {
    
    @Test("네트워크 정상 응답 시 fetchUserProfile이 올바른 유저 정보를 반환하는가")
    func testFetchUserProfileSuccess() async throws {
        // Given
        let mockResponse = SpotifyUserProfileResponse(
            display_name: "TestUser",
            id: "user123",
            images: [SpotifyImage(url: "https://example.com/test.png", height: nil, width: nil)]
        )
        let mockNetwork = MockNetworkManager(responseToReturn: mockResponse)
        let mockKeychain = MockKeychainService(storage: ["SpotifyAccessToken": "dummy-token"])
        let sut = SpotifyAuthServiceImpl(networkManager: mockNetwork, keychainService: mockKeychain)
        
        // When
        let result = try await sut.fetchUserProfile()
        
        // Then
        #expect(result.name == "TestUser")
        #expect(result.imageURL?.absoluteString == "https://example.com/test.png")
    }

    @Test("저장된 액세스 토큰이 없을 때 fetchUserProfile이 에러를 던지는가")
    func testFetchUserProfileWithoutToken() async {
        // Given
        let mockNetwork = MockNetworkManager()
        let mockKeychain = MockKeychainService()
        let sut = SpotifyAuthServiceImpl(networkManager: mockNetwork, keychainService: mockKeychain)
        
        // When & Then
        await #expect(throws: URLError.self) {
            _ = try await sut.fetchUserProfile()
        }
    }

    @Test("네트워크 에러 발생 시 fetchUserProfile이 해당 에러를 던지는가")
    func testFetchUserProfileNetworkFailure() async {
        // Given
        struct TestError: Error {}
        let mockNetwork = MockNetworkManager(errorToThrow: TestError())
        let mockKeychain = MockKeychainService(storage: ["SpotifyAccessToken": "dummy-token"])
        let sut = SpotifyAuthServiceImpl(networkManager: mockNetwork, keychainService: mockKeychain)
        
        // When & Then
        await #expect(throws: TestError.self) {
            _ = try await sut.fetchUserProfile()
        }
    }
    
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

    @Test("클라이언트 크리덴셜 토큰을 성공적으로 발급 및 캐싱하는가")
    func testGetClientCredentialsToken() async throws {
        // Given
        let mockResponse = SpotifyTokenResponse(
            access_token: "new-client-token",
            token_type: "Bearer",
            expires_in: 3600,
            refresh_token: nil
        )
        let mockNetwork = MockNetworkManager(responseToReturn: mockResponse)
        let mockKeychain = MockKeychainService()
        let mockStorage = MockKeyValueStorageService()
        let sut = SpotifyAuthServiceImpl(
            networkManager: mockNetwork,
            keychainService: mockKeychain,
            keyValueStorage: mockStorage
        )
        
        // When
        let token = try await sut.getClientCredentialsToken()
        
        // Then
        #expect(token == "new-client-token")
        #expect(mockStorage.string(forKey: "SpotifyClientToken") == "new-client-token")
    }

    // MARK: - 1순위: Access Token 만료 확인 + Refresh Token 갱신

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

    // MARK: - 2순위: 동시 요청 방지

    @Test("동시에 client token 요청 시 네트워크 요청이 1회만 발생하는가")
    func testConcurrentClientTokenRequestsCoalesce() async throws {
        // Given
        let mockResponse = SpotifyTokenResponse(
            access_token: "shared-client-token",
            token_type: "Bearer",
            expires_in: 3600,
            refresh_token: nil
        )
        let mockNetwork = MockNetworkManager(responseToReturn: mockResponse)
        mockNetwork.delay = .milliseconds(50)
        let mockStorage = MockKeyValueStorageService()
        let sut = SpotifyAuthServiceImpl(
            networkManager: mockNetwork,
            keychainService: MockKeychainService(),
            keyValueStorage: mockStorage
        )

        // When
        async let token1 = sut.getClientCredentialsToken()
        async let token2 = sut.getClientCredentialsToken()
        async let token3 = sut.getClientCredentialsToken()

        let results = try await [token1, token2, token3]

        // Then
        #expect(results.allSatisfy { $0 == "shared-client-token" })
        #expect(mockNetwork.requestCount == 1)
    }
}
