/// 음악 앱 계정 연결을 끊는다. 확인 없이 바로 토큰을 지운다(SET-001). 구현은 플랫폼.
@MainActor
public protocol DisconnectMusicUseCase: AnyObject {
    func execute()
}
