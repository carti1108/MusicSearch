import SharedArchiveDomain

@MainActor
public final class StubCheckMusicAuthorizationUseCase: CheckMusicAuthorizationUseCase {
    public var isAuthorized: Bool

    public init(isAuthorized: Bool) {
        self.isAuthorized = isAuthorized
    }

    public func execute() -> Bool { isAuthorized }
}

public struct StubAuthorizationError: Error, Equatable {
    public init() {}
}

/// 성공하면 연결된 확인 대역을 연결됨으로 바꾼다.
@MainActor
public final class StubAuthorizeMusicUseCase: AuthorizeMusicUseCase {
    public private(set) var callCount = 0
    private let check: StubCheckMusicAuthorizationUseCase
    private let succeeds: Bool

    public init(check: StubCheckMusicAuthorizationUseCase, succeeds: Bool = true) {
        self.check = check
        self.succeeds = succeeds
    }

    public func execute() async throws {
        callCount += 1
        guard succeeds else { throw StubAuthorizationError() }
        check.isAuthorized = true
    }
}
