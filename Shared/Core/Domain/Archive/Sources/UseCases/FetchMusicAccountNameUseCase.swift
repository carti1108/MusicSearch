/// 연결된 음악 앱 계정의 닉네임(SET-001). 닉네임이 없으면 nil. 구현은 플랫폼.
@MainActor
public protocol FetchMusicAccountNameUseCase: AnyObject {
    func execute() async throws -> String?
}
