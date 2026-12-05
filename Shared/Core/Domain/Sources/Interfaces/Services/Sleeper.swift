/// 기다림의 포트. 디바운스처럼 시간이 걸린 로직을 테스트가 시간을 넘겨 가며 검증할 수 있게 한다.
@MainActor
public protocol Sleeper: AnyObject {
    /// `duration`만큼 기다린다. 기다리는 Task가 취소되면 `CancellationError`를 던진다.
    func sleep(for duration: Duration) async throws(CancellationError)
}
