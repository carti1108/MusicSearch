import SharedCommonDomain

/// `Task.sleep`으로 기다리는 실제 구현.
@MainActor
public final class TaskSleeper: Sleeper {
    public init() {}

    public func sleep(for duration: Duration) async throws(CancellationError) {
        do {
            try await Task.sleep(for: duration)
        } catch {
            throw CancellationError()
        }
    }
}
