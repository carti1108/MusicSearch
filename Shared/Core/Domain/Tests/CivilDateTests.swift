import Foundation
import SharedDomain
import Testing

/// Core는 Foundation을 쓰지 않으므로, 순수 계산이 Foundation 그레고리력과 같은지 테스트에서만 대조한다.
@Suite("CivilDate")
struct CivilDateTests {
    @Test("1970-01-01은 0일, 목요일이다")
    func epoch() {
        let date = CivilDate(daysSince1970: 0)
        #expect(date == CivilDate(year: 1970, month: 1, day: 1))
        #expect(date.weekday == 5)
    }

    @Test("윤년 2월 29일과 1970년 이전 날짜도 왕복한다", arguments: [
        CivilDate(year: 2024, month: 2, day: 29),
        CivilDate(year: 1969, month: 12, day: 31),
        CivilDate(year: 2000, month: 3, day: 1),
    ])
    func roundTrip(date: CivilDate) {
        #expect(CivilDate(daysSince1970: date.daysSince1970) == date)
    }

    @Test("ISO 날짜 문자열의 앞 10자를 읽는다")
    func parsesISODatePrefix() {
        #expect(CivilDate(isoDate: "1993-06-01T07:00:00Z") == CivilDate(year: 1993, month: 6, day: 1))
        #expect(CivilDate(isoDate: "2024-02-29") == CivilDate(year: 2024, month: 2, day: 29))
        #expect(CivilDate(isoDate: "1993") == nil)
        #expect(CivilDate(isoDate: "1993-13-01") == nil)
        #expect(CivilDate(isoDate: "abcd-ef-gh") == nil)
    }

    @Test("토요일에 시작하는 달은 다음 날(일요일)부터 2주차다")
    func weekBoundaryWhenMonthStartsOnSaturday() {
        // 2026-08-01은 토요일
        #expect(CivilDate(year: 2026, month: 8, day: 1).weekOfMonth == 1)
        #expect(CivilDate(year: 2026, month: 8, day: 2).weekOfMonth == 2)
    }

    @Test("2025–2026년 모든 날의 요일·주차가 Foundation 그레고리력(일요일 시작)과 같다")
    func matchesFoundationGregorian() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let start = CivilDate(year: 2025, month: 1, day: 1).daysSince1970
        for days in start..<(start + 730) {
            let date = Date(timeIntervalSince1970: Double(days) * 86_400)
            let expected = calendar.dateComponents([.year, .month, .day, .weekday, .weekOfMonth], from: date)
            let civil = CivilDate(daysSince1970: days)
            #expect(civil == CivilDate(year: expected.year!, month: expected.month!, day: expected.day!))
            #expect(civil.weekday == expected.weekday!)
            #expect(civil.weekOfMonth == expected.weekOfMonth!)
        }
    }
}
