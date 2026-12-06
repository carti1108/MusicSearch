import SharedCommonDomain

/// 시각을 기기 시간대의 날짜로 바꾼다. 시간대 정보는 플랫폼에만 있어서 플랫폼이 구현한다.
public protocol ArchiveCalendar: Sendable {
    func civilDate(of timestamp: Timestamp) -> CivilDate
}
