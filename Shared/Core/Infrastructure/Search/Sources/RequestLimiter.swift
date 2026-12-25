import SharedCommonDomain

/// 최근 `window` 동안 보낸 요청이 `limit`개를 넘지 않도록 온 순서대로 기다리게 한다.
/// 한도 안에서는 바로 보내므로, 요청마다 일정하게 쉬는 방식과 달리 한두 번뿐인 조회가 늦어지지 않는다.
@MainActor
final class RequestLimiter {
    private let limit: Int
    private let window: Duration
    private let sleeper: any Sleeper
    private let now: @MainActor () -> ContinuousClock.Instant
    /// 보냈거나 보내기로 예약한 시각. 이른 순이다.
    private var turns: [ContinuousClock.Instant] = []

    init(limit: Int, window: Duration, sleeper: any Sleeper, now: @escaping @MainActor () -> ContinuousClock.Instant) {
        self.limit = limit
        self.window = window
        self.sleeper = sleeper
        self.now = now
    }

    /// 보낼 차례가 될 때까지 기다린다. 취소되면 잡아 둔 차례를 돌려준다.
    func waitForTurn() async throws(CancellationError) {
        let current = now()
        turns = turns.filter { $0 + window > current }
        let turn = turns.count < limit ? current : turns[turns.count - limit] + window
        turns.append(turn)
        guard turn > current else { return }
        do {
            try await sleeper.sleep(for: turn - current)
        } catch {
            if let index = turns.lastIndex(of: turn) { turns.remove(at: index) }
            throw error
        }
    }
}
