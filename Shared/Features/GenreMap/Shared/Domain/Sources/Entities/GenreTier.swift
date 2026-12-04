/// 세부장르의 3단계 위계(MAP-001).
public enum GenreTier: Equatable, Sendable {
    /// 아카이브 1건 이상. 강조 정도에 쓰는 건수와 기준점 수.
    case mine(itemCount: Int, anchorCount: Int)
    /// 아카이브 0건이고 내 영역 세부장르의 `neighborIds`·`parentIds`에 든 장르. 연결된 내 장르(지도 순서).
    /// 아카이브가 비었으면 모든 장르가 빈 목록으로 여기에 든다.
    case adjacentUnexplored(connectedMineIDs: [String])
    case distant
}
