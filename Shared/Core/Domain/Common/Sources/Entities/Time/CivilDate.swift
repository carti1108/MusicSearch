/// 시간대가 없는 그레고리력 날짜. 폴더 분류(ARC-007)에 쓴다.
public struct CivilDate: Hashable, Sendable {
    public let year: Int
    public let month: Int
    public let day: Int

    public init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    /// `yyyy-MM-dd`로 시작하는 문자열에서 날짜를 읽는다. 형식이 다르거나 없는 날짜면 nil.
    public init?(isoDate: String) {
        let prefix = Array(isoDate.utf8.prefix(10))
        guard prefix.count == 10, prefix[4] == UInt8(ascii: "-"), prefix[7] == UInt8(ascii: "-"),
              let year = Self.number(prefix[0..<4]),
              let month = Self.number(prefix[5..<7]),
              let day = Self.number(prefix[8..<10])
        else { return nil }
        let candidate = CivilDate(year: year, month: month, day: day)
        guard CivilDate(daysSince1970: candidate.daysSince1970) == candidate else { return nil }
        self = candidate
    }

    private static func number(_ digits: ArraySlice<UInt8>) -> Int? {
        var value = 0
        for digit in digits {
            guard (UInt8(ascii: "0")...UInt8(ascii: "9")).contains(digit) else { return nil }
            value = value * 10 + Int(digit - UInt8(ascii: "0"))
        }
        return value
    }

    /// 1970-01-01부터의 일수에서 날짜를 만든다(Howard Hinnant `civil_from_days`).
    public init(daysSince1970 days: Int) {
        let shifted = days + 719_468
        let era = (shifted >= 0 ? shifted : shifted - 146_096) / 146_097
        let dayOfEra = shifted - era * 146_097
        let yearOfEra = (dayOfEra - dayOfEra / 1_460 + dayOfEra / 36_524 - dayOfEra / 146_096) / 365
        let dayOfYear = dayOfEra - (365 * yearOfEra + yearOfEra / 4 - yearOfEra / 100)
        let monthIndex = (5 * dayOfYear + 2) / 153
        let day = dayOfYear - (153 * monthIndex + 2) / 5 + 1
        let month = monthIndex < 10 ? monthIndex + 3 : monthIndex - 9
        self.init(year: yearOfEra + era * 400 + (month <= 2 ? 1 : 0), month: month, day: day)
    }

    /// 1970-01-01부터의 일수(Howard Hinnant `days_from_civil`).
    public var daysSince1970: Int {
        let shiftedYear = month <= 2 ? year - 1 : year
        let era = (shiftedYear >= 0 ? shiftedYear : shiftedYear - 399) / 400
        let yearOfEra = shiftedYear - era * 400
        let dayOfYear = (153 * (month > 2 ? month - 3 : month + 9) + 2) / 5 + day - 1
        let dayOfEra = yearOfEra * 365 + yearOfEra / 4 - yearOfEra / 100 + dayOfYear
        return era * 146_097 + dayOfEra - 719_468
    }

    /// 요일. 1 = 일요일 … 7 = 토요일(Foundation `weekday`와 같음).
    public var weekday: Int {
        let fromThursday = (daysSince1970 % 7 + 7) % 7
        return (fromThursday + 4) % 7 + 1
    }

    /// 월 안의 주차. 일요일 시작, 1일이 든 주가 1주차.
    public var weekOfMonth: Int {
        let firstWeekday = CivilDate(year: year, month: month, day: 1).weekday
        return (day - 1 + firstWeekday - 1) / 7 + 1
    }
}
