/// 플레이리스트 내보내기 진행 상황(ARC-012, ARC-013).
public struct ExportProgress: Equatable, Sendable {
    public let totalCount: Int
    public let currentCount: Int
    public let failures: [ExportFailure]
    public let isComplete: Bool
    /// 작업 전체를 멈춘 오류. 있으면 `isComplete`도 true다.
    public let fatalError: ExportError?

    public init(totalCount: Int, currentCount: Int, failures: [ExportFailure] = [], isComplete: Bool = false, fatalError: ExportError? = nil) {
        self.totalCount = totalCount
        self.currentCount = currentCount
        self.failures = failures
        self.isComplete = isComplete
        self.fatalError = fatalError
    }

    public var successCount: Int { currentCount - failures.count }
}
