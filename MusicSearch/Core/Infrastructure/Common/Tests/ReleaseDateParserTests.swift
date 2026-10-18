import Testing
import Foundation
@testable import MSInfrastructure

struct ReleaseDateParserTests {
	private func components(_ date: Date?) -> DateComponents? {
		date.map { Calendar.current.dateComponents([.year, .month, .day], from: $0) }
	}

	@Test("yyyy-MM-dd 형식을 파싱한다")
	func parsesFullDate() {
		let result = self.components(ReleaseDateParser.parse("2021-05-14"))
		#expect(result?.year == 2021)
		#expect(result?.month == 5)
		#expect(result?.day == 14)
	}

	@Test("yyyy-MM 형식을 파싱한다")
	func parsesYearMonth() {
		let result = self.components(ReleaseDateParser.parse("2021-05"))
		#expect(result?.year == 2021)
		#expect(result?.month == 5)
		#expect(result?.day == 1)
	}

	@Test("yyyy 형식을 파싱한다")
	func parsesYear() {
		let result = self.components(ReleaseDateParser.parse("2021"))
		#expect(result?.year == 2021)
		#expect(result?.month == 1)
		#expect(result?.day == 1)
	}

	@Test("nil, 빈 문자열, 알 수 없는 형식은 nil이다", arguments: [nil, "", "  ", "not-a-date", "2021/05/14"])
	func returnsNilForInvalidInput(_ input: String?) {
		#expect(ReleaseDateParser.parse(input) == nil)
	}
}
