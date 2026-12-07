import MSDomain
import SharedArchiveDomain
import SharedCommonDomain

/// 사용자가 고른 음악 앱(SET-002). 기존 설정 저장소(`MusicAppPreferenceRepository`) 값을 Shared 값으로 바꾼다.
@MainActor
public final class MusicAppPreferenceImpl: MusicAppPreference {
    private let repository: any MusicAppPreferenceRepository

    public init(repository: any MusicAppPreferenceRepository) {
        self.repository = repository
    }

    public var selectedApp: SharedCommonDomain.MusicApp {
        switch repository.current() {
        case .spotify: .spotify
        case .appleMusic: .appleMusic
        }
    }
}

/// Spotify 계정이 연결돼 있는지(ARC-011). 저장된 토큰이 있으면 연결된 것으로 본다.
@MainActor
public final class CheckMusicAuthorizationUseCaseImpl: CheckMusicAuthorizationUseCase {
    private let authService: any MusicAuthService

    public init(authService: any MusicAuthService) {
        self.authService = authService
    }

    public func execute() -> Bool {
        authService.getAccessToken() != nil
    }
}

/// Spotify 로그인(ARC-011). 기존 인증 서비스의 PKCE 흐름을 그대로 쓴다. 기존 MSDomain의 `AuthorizeMusicUseCaseImpl`과 이름이 겹치지 않게 앞에 Spotify를 붙였다.
@MainActor
public final class SpotifyAuthorizeMusicUseCaseImpl: SharedArchiveDomain.AuthorizeMusicUseCase {
    private let authService: any MusicAuthService

    public init(authService: any MusicAuthService) {
        self.authService = authService
    }

    public func execute() async throws {
        try await authService.authorize()
    }
}
