import RIBs

/// 장르 맵 화면 계약(carti-RIBs-Swift ADR-0048). 플랫폼이 구현하고, Router가 크레이트 화면을 `crate` 슬롯에 둔다.
public typealias GenreMapViewContract = SlotViewContract<GenreMapViewState, GenreMapViewAction, GenreMapSlot>
