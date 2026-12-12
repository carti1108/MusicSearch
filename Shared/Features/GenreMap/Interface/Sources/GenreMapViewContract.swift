import RIBs

/// 장르 맵 화면 계약(carti-RIBs-Swift ADR-0048). 플랫폼이 구현한다. 자식 화면은 없다.
public typealias GenreMapViewContract = StateViewContract<GenreMapViewState, GenreMapViewAction>
