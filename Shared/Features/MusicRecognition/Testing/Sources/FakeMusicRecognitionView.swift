import RIBs
import SharedFeatureMusicRecognitionInterface

/// 받은 상태를 순서대로 기록하는 가짜 음악 인식 화면. `MusicRecognitionViewContract`를 따른다.
/// Swift 6.2는 제네릭 인자가 붙은 프로토콜 별칭을 상속 절에 쓰지 못해 `StateViewContract`로 적고 연관 타입은 멤버에서 추론시킨다.
@MainActor
public final class FakeMusicRecognitionView: StateViewContract {
    public var onAction: (@MainActor (MusicRecognitionViewAction) -> Void)?
    public private(set) var states: [MusicRecognitionViewState] = []
    public var state: MusicRecognitionViewState? { states.last }

    public init() {}

    public func render(_ state: MusicRecognitionViewState) { states.append(state) }
}
