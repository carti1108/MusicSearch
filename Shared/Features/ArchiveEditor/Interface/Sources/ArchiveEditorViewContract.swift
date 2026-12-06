import RIBs

/// 기록 화면 계약(carti-RIBs-Swift ADR-0048). 플랫폼이 구현하고, Router가 검색 화면을 `search` 슬롯에 둔다.
public typealias ArchiveEditorViewContract = SlotViewContract<ArchiveEditorViewState, ArchiveEditorViewAction, ArchiveEditorSlot>
