import RIBs

/// 음악 인식 화면 계약(carti-RIBs-Swift ADR-0048). 플랫폼이 구현한다.
public typealias MusicRecognitionViewContract = StateViewContract<MusicRecognitionViewState, MusicRecognitionViewAction>
