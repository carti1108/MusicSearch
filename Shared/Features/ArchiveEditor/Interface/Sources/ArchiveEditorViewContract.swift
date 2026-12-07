import RIBs

/// 기록 화면 계약(carti-RIBs-Swift ADR-0048). 플랫폼이 구현한다. 검색은 이 화면의 자식이 아니다(검색 → 기록 순서).
public typealias ArchiveEditorViewContract = StateViewContract<ArchiveEditorViewState, ArchiveEditorViewAction>
