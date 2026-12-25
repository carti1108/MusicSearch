import SharedTimeTesting
@testable import SharedSearchInfrastructure
import Testing

/// 1분에 2번까지 허용하는 제한기와, 차례를 얻은 요청 이름.
@MainActor
private final class Fixture {
    let sleeper = ManualSleeper()
    let limiter: RequestLimiter
    private(set) var passed: [String] = []

    init() {
        let start = ContinuousClock.now
        limiter = RequestLimiter(limit: 2, window: .seconds(60), sleeper: sleeper) { [sleeper] in start + sleeper.now }
    }

    /// 0초와 10초에 한 번씩 보내 한도를 채운다. 다음 차례는 60초, 70초, 120초다.
    func fillLimit() async {
        await request("1")
        await sleeper.advance(by: .seconds(10))
        await request("2")
    }

    @discardableResult
    func request(_ name: String) async -> Task<Void, Never> {
        let task = Task {
            do {
                try await limiter.waitForTurn()
                passed.append(name)
            } catch {
                passed.append("\(name) 취소")
            }
        }
        await runCurrent()
        return task
    }
}

@MainActor
struct RequestLimiterTests {
    @Test func 한도안일때_요청하면_기다리지않는지() async {
        // given
        let fixture = Fixture()

        // when
        await fixture.request("1")
        await fixture.request("2")

        // then
        #expect(fixture.passed == ["1", "2"])
    }

    @Test func 한도를채웠을때_첫요청뒤1분이되기전이면_기다리는지() async {
        // given
        let fixture = Fixture()
        await fixture.fillLimit()
        await fixture.request("3")

        // when
        await fixture.sleeper.advance(by: .seconds(49))

        // then
        #expect(fixture.passed == ["1", "2"])
    }

    @Test func 한도를채웠을때_첫요청뒤1분이지나면_보내는지() async {
        // given
        let fixture = Fixture()
        await fixture.fillLimit()
        await fixture.request("3")

        // when
        await fixture.sleeper.advance(by: .seconds(50))

        // then
        #expect(fixture.passed == ["1", "2", "3"])
    }

    @Test func 여러요청이기다릴때_시간이지나면_온순서대로한도만큼만보내는지() async {
        // given
        let fixture = Fixture()
        await fixture.fillLimit()
        for name in ["3", "4", "5"] { await fixture.request(name) }

        // when
        await fixture.sleeper.advance(by: .seconds(109))

        // then
        #expect(fixture.passed == ["1", "2", "3", "4"])
    }

    @Test func 기다리는요청이취소됐을때_다음요청을보내면_빈차례를쓰는지() async {
        // given
        let fixture = Fixture()
        await fixture.fillLimit()
        await fixture.request("3")
        let cancelled = await fixture.request("4")
        cancelled.cancel()
        await cancelled.value
        await fixture.request("5")

        // when
        await fixture.sleeper.advance(by: .seconds(60))

        // then
        #expect(fixture.passed == ["1", "2", "4 취소", "3", "5"])
    }
}
