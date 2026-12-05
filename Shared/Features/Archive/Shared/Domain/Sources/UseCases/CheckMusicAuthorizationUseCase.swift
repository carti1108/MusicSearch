/// 내보내기에 쓸 음악 앱 계정이 연결돼 있는지(ARC-011). 구현은 플랫폼(#43).
@MainActor
public protocol CheckMusicAuthorizationUseCase: AnyObject {
    func execute() -> Bool
}
