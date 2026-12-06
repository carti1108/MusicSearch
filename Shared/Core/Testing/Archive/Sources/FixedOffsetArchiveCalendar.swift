import SharedArchiveDomain
import SharedCommonDomain

/// UTC에서 고정 시차만큼 옮긴 달력과 멈춘 시계. 테스트에서 기기 시간대와 현재 시각 대신 쓴다.
public struct FixedOffsetArchiveCalendar: ArchiveCalendar {
    private static let secondsPerDay = 86_400.0

    private let offsetSeconds: Int
    private let current: Timestamp

    public init(offsetSeconds: Int, now: Timestamp = Timestamp(secondsSince1970: 0)) {
        self.offsetSeconds = offsetSeconds
        current = now
    }

    public func now() -> Timestamp { current }

    public func civilDate(of timestamp: Timestamp) -> CivilDate {
        let local = timestamp.secondsSince1970 + Double(offsetSeconds)
        return CivilDate(daysSince1970: Int((local / Self.secondsPerDay).rounded(.down)))
    }

    public func startOfDay(_ date: CivilDate) -> Timestamp {
        Timestamp(secondsSince1970: Double(date.daysSince1970) * Self.secondsPerDay - Double(offsetSeconds))
    }
}
