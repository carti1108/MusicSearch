import SharedCommonDomain

/// 현재 시각과 기기 시간대의 날짜 변환. 시계와 시간대 정보는 플랫폼에만 있어서 플랫폼이 구현한다.
public protocol ArchiveCalendar: Sendable {
    func now() -> Timestamp
    func civilDate(of timestamp: Timestamp) -> CivilDate
    /// 기기 시간대에서 그 날짜가 시작하는 시각.
    func startOfDay(_ date: CivilDate) -> Timestamp
}
