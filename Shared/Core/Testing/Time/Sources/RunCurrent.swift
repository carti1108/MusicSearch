/// 메인 액터에 쌓인 Task가 다음 대기 지점까지 돌도록 양보한다.
@MainActor
public func runCurrent() async {
    for _ in 0..<50 { await Task.yield() }
}

/// `condition`이 참이 될 때까지 기다린다. 액터를 건너가는 작업은 메인 액터 양보 횟수로 끝을 보장할 수 없어,
/// 짧게 쉬며 다시 확인한다. `timeout`이 지나면 그대로 돌아오고, 이어지는 `#expect`가 실패를 알린다.
@MainActor
public func runUntil(timeout: Duration = .seconds(2), _ condition: @MainActor () -> Bool) async {
    let clock = ContinuousClock()
    let deadline = clock.now.advanced(by: timeout)
    while !condition(), clock.now < deadline {
        try? await Task.sleep(for: pollInterval)
    }
}

private let pollInterval: Duration = .milliseconds(1)
