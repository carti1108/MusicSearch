import Foundation
import SharedArchiveDomain
import SharedCommonDomain

/// 기기 시간대의 그레고리력으로 날짜를 바꾼다.
public struct ArchiveCalendarImpl: ArchiveCalendar {
    private let calendar: Calendar
    private let currentDate: @Sendable () -> Date

    public init(timeZone: TimeZone = .current, now: @escaping @Sendable () -> Date = { Date() }) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        self.calendar = calendar
        currentDate = now
    }

    public func now() -> Timestamp {
        Timestamp(date: currentDate())
    }

    public func civilDate(of timestamp: Timestamp) -> CivilDate {
        let components = calendar.dateComponents([.year, .month, .day], from: timestamp.date)
        return CivilDate(year: components.year ?? 1970, month: components.month ?? 1, day: components.day ?? 1)
    }

    public func startOfDay(_ date: CivilDate) -> Timestamp {
        let components = DateComponents(year: date.year, month: date.month, day: date.day)
        return Timestamp(date: calendar.date(from: components) ?? Date(timeIntervalSince1970: 0))
    }
}

/// 새 항목 ID는 UUID 문자열이다(ARC-003).
@MainActor
public final class ArchiveItemIDGeneratorImpl: ArchiveItemIDGenerator {
    public init() {}

    public func makeID() -> ArchiveItemID {
        ArchiveItemID(UUID().uuidString)
    }
}

/// 서버 요청에 쓰는 기기 지역 코드. 로케일에 지역이 없으면 US.
public enum DeviceRegion {
    public static let fallback = "US"

    public static func code(of locale: Locale = .current) -> String {
        locale.region?.identifier ?? fallback
    }
}
