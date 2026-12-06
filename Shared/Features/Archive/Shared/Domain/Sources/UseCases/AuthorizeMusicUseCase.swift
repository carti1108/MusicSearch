/// 음악 앱 계정 연결(로그인)을 진행한다(ARC-011). 구현은 플랫폼(#43).
@MainActor
public protocol AuthorizeMusicUseCase: AnyObject {
    func execute() async throws
}
