import Observation

/// SwiftUI 화면이 보는 상태와 동작 출구. Shared Interactor가 `render`로 상태를 넣고, 화면은 `send`로 동작을 보낸다.
@MainActor
@Observable
public final class ScreenModel<State: Equatable, Action> {
    /// 첫 `render` 전에는 nil.
    public internal(set) var state: State?
    @ObservationIgnored var onAction: (@MainActor (Action) -> Void)?

    public init() {}

    public func send(_ action: Action) {
        onAction?(action)
    }
}
