//
//  ReleaseDateParser.swift
//  MusicSearch
//

import Foundation

/// `yyyy-MM-dd`, `yyyy-MM`, `yyyy` 세 형식의 발매일 문자열을 `Date`로 변환한다.
/// 표시 쪽 포맷터와 같은 기준(현재 타임존)으로 해석해 날짜가 하루 어긋나지 않게 한다.
public enum ReleaseDateParser {
	// DateFormatter는 문자열 앞부분만 맞아도 성공하므로(예: "2021/05/14" -> yyyy) 형식을 먼저 엄격히 확인한다.
	private static let formats: [(pattern: String, format: String)] = [
		(#"^\d{4}-\d{2}-\d{2}$"#, "yyyy-MM-dd"),
		(#"^\d{4}-\d{2}$"#, "yyyy-MM"),
		(#"^\d{4}$"#, "yyyy")
	]

	public static func parse(_ string: String?) -> Date? {
		guard let string = string?.trimmingCharacters(in: .whitespaces), !string.isEmpty else {
			return nil
		}

		guard let match = self.formats.first(where: {
			string.range(of: $0.pattern, options: .regularExpression) != nil
		}) else {
			return nil
		}

		let formatter = DateFormatter()
		formatter.locale = Locale(identifier: "en_US_POSIX")
		formatter.dateFormat = match.format
		return formatter.date(from: string)
	}
}
