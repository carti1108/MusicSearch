import Foundation
import IOSPlatform
import SharedCommonDomain
import Testing

/// 기기 시간대 기준 날짜 변환(ARC-007 폴더 분류).
final class ArchiveCalendarImplTests {
    private let seoul = TimeZone(identifier: "Asia/Seoul")!

    @Test func 서울시간대일때_UTC전날15시를변환하면_다음날날짜인지() {
        // given
        let calendar = ArchiveCalendarImpl(timeZone: seoul)
        let utc20260401At15 = Timestamp(secondsSince1970: 1_775_055_600)

        // when / then
        #expect(calendar.civilDate(of: utc20260401At15) == CivilDate(year: 2026, month: 4, day: 2))
    }

    @Test func 서울시간대일때_날짜의시작을구하면_UTC전날15시인지() {
        // given
        let calendar = ArchiveCalendarImpl(timeZone: seoul)

        // when
        let start = calendar.startOfDay(CivilDate(year: 2026, month: 4, day: 2))

        // then
        #expect(start == Timestamp(secondsSince1970: 1_775_055_600))
    }

    @Test func 시계를주입했을때_현재시각은_시계값인지() {
        // given
        let calendar = ArchiveCalendarImpl(timeZone: seoul, now: { Date(timeIntervalSince1970: 42) })

        // when / then
        #expect(calendar.now() == Timestamp(secondsSince1970: 42))
    }
}

/// 새 항목 ID는 UUID 문자열이다(ARC-003).
@MainActor
final class ArchiveItemIDGeneratorImplTests {
    @Test func 생성기로_ID를두번만들면_서로다른UUID인지() {
        // given
        let generator = ArchiveItemIDGeneratorImpl()

        // when
        let first = generator.makeID()
        let second = generator.makeID()

        // then
        #expect(UUID(uuidString: first.rawValue) != nil)
        #expect(first != second)
    }
}

/// 서버 요청에 쓰는 기기 지역 코드.
final class DeviceRegionTests {
    @Test func 지역이있는로케일일때_지역코드는_로케일의지역인지() {
        #expect(DeviceRegion.code(of: Locale(identifier: "ko_KR")) == "KR")
    }

    @Test func 지역이없는로케일일때_지역코드는_US인지() {
        #expect(DeviceRegion.code(of: Locale(identifier: "ko")) == "US")
    }
}
