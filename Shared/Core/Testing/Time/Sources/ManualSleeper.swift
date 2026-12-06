import SharedCommonDomain

/// 시간을 테스트가 넘기는 `Sleeper`. 실제로 자지 않는다.
@MainActor
public final class ManualSleeper: Sleeper {
    private struct Waiter {
        let deadline: Duration
        let continuation: CheckedContinuation<Void, Never>
    }

    public private(set) var now: Duration = .zero
    private var waiters: [UInt64: Waiter] = [:]
    private var nextID: UInt64 = 0

    public init() {}

    public func sleep(for duration: Duration) async throws(CancellationError) {
        let id = nextID
        nextID += 1
        let deadline = now + duration
        await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                if Task.isCancelled {
                    continuation.resume()
                } else {
                    waiters[id] = Waiter(deadline: deadline, continuation: continuation)
                }
            }
        } onCancel: {
            Task { @MainActor in self.wake(id) }
        }
        if Task.isCancelled { throw CancellationError() }
    }

    /// `duration`만큼 시간을 넘기며 마감이 지난 대기를 순서대로 깨운다.
    public func advance(by duration: Duration) async {
        let target = now + duration
        while let (id, waiter) = waiters.filter({ $0.value.deadline <= target })
            .min(by: { $0.value.deadline < $1.value.deadline })
        {
            now = waiter.deadline
            wake(id)
            await runCurrent()
        }
        now = target
        await runCurrent()
    }

    private func wake(_ id: UInt64) {
        waiters.removeValue(forKey: id)?.continuation.resume()
    }
}
