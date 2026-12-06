import SharedArchiveDomain
import SharedCommonDomain

/// UTC에서 고정 시차만큼 옮긴 달력. 테스트에서 기기 시간대 대신 쓴다.
public struct FixedOffsetArchiveCalendar: ArchiveCalendar {
    private let offsetSeconds: Int

    public init(offsetSeconds: Int) {
        self.offsetSeconds = offsetSeconds
    }

    public func civilDate(of timestamp: Timestamp) -> CivilDate {
        let local = timestamp.secondsSince1970 + Double(offsetSeconds)
        return CivilDate(daysSince1970: Int((local / 86_400).rounded(.down)))
    }
}
