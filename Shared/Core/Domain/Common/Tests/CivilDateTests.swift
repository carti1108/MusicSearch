import Foundation
import SharedCommonDomain
import Testing

/// Core는 Foundation을 쓰지 않으므로, 순수 계산이 Foundation 그레고리력과 같은지 테스트에서만 대조한다.
struct CivilDateTests {
    @Test func 일수가0일때_1970년1월1일목요일인지() {
        // when / then
        let date = CivilDate(daysSince1970: 0)
        #expect(date == CivilDate(year: 1970, month: 1, day: 1))
        #expect(date.weekday == 5)
    }

    @Test(arguments: [
        CivilDate(year: 2024, month: 2, day: 29),
        CivilDate(year: 1969, month: 12, day: 31),
        CivilDate(year: 2000, month: 3, day: 1),
    ])
    func 날짜를일수로바꿨다되돌리면_같은날짜인지(date: CivilDate) {
        // when / then
        #expect(CivilDate(daysSince1970: date.daysSince1970) == date)
    }

    @Test func ISO날짜문자열일때_앞10자만읽고잘못된형식은nil인지() {
        // when / then
        #expect(CivilDate(isoDate: "1993-06-01T07:00:00Z") == CivilDate(year: 1993, month: 6, day: 1))
        #expect(CivilDate(isoDate: "2024-02-29") == CivilDate(year: 2024, month: 2, day: 29))
        #expect(CivilDate(isoDate: "1993") == nil)
        #expect(CivilDate(isoDate: "1993-13-01") == nil)
        #expect(CivilDate(isoDate: "abcd-ef-gh") == nil)
    }

    @Test func 토요일에시작하는달일때_다음날일요일부터2주차인지() {
        // when / then (2026-08-01은 토요일)
        #expect(CivilDate(year: 2026, month: 8, day: 1).weekOfMonth == 1)
        #expect(CivilDate(year: 2026, month: 8, day: 2).weekOfMonth == 2)
    }

    @Test func 날짜가2025년과2026년사이일때_요일과주차가Foundation그레고리력과같은지() {
        // given
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        let start = CivilDate(year: 2025, month: 1, day: 1).daysSince1970

        // when / then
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
