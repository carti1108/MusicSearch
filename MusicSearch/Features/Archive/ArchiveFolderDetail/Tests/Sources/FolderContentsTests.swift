//
//  FolderContentsTests.swift
//  MusicSearch
//

import Foundation
import Testing
import ArchiveDomain
import ArchiveSharedTesting

/// ARC-007: 연도 → 월 → 주차 → 곡 목록. 저장소 프로토콜의 기본 구현을 목 저장소로 검증한다.
@Suite struct FolderContentsTests {
	private static let calendar = Calendar(identifier: .gregorian)

	private static func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
		Self.calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
	}

	private let tracks: [ArchivedTrack] = [
		.stub(title: "A", releaseDate: Self.date(2024, 3, 1), listenDate: Self.date(2026, 3, 2)),
		.stub(title: "B", releaseDate: nil, listenDate: Self.date(2026, 10, 1)),
		.stub(title: "C", releaseDate: Self.date(2024, 3, 20), listenDate: Self.date(2026, 10, 15)),
		.stub(title: "D", releaseDate: nil, listenDate: Self.date(2025, 10, 15)),
	]

	private func contents(_ type: FolderType) async throws -> FolderContents {
		try await MockArchiveRepository(tracks: self.tracks)
			.fetchFolderContents(for: FolderItem(title: "", subtitle: "", type: type))
	}

	@Test func listenYearShowsMonths() async throws {
		let result = try await self.contents(.listenYear(year: "2026"))
		#expect(result.tracks == nil)
		#expect(result.folders == [
			FolderItem(title: "03월", subtitle: "1 곡", type: .listenMonth(year: "2026", month: "03")),
			FolderItem(title: "10월", subtitle: "2 곡", type: .listenMonth(year: "2026", month: "10")),
		])
	}

	@Test func listenMonthShowsWeeks() async throws {
		let result = try await self.contents(.listenMonth(year: "2026", month: "10"))
		#expect(result.folders == [
			FolderItem(title: "1주차", subtitle: "1 곡", type: .listenWeek(year: "2026", month: "10", week: "1")),
			FolderItem(title: "3주차", subtitle: "1 곡", type: .listenWeek(year: "2026", month: "10", week: "3")),
		])
	}

	@Test func listenWeekShowsTracks() async throws {
		let result = try await self.contents(.listenWeek(year: "2026", month: "10", week: "3"))
		#expect(result.folders == nil)
		#expect(result.tracks?.map(\.title) == ["C"])
	}

	@Test func releaseYearSkipsTracksWithoutReleaseDate() async throws {
		let result = try await self.contents(.releaseYear(year: "2024"))
		#expect(result.folders == [
			FolderItem(title: "03월", subtitle: "2 곡", type: .releaseMonth(year: "2024", month: "03")),
		])
	}

	@Test func genreShowsTracksDirectly() async throws {
		let result = try await self.contents(.genre(name: "Pop"))
		#expect(result.folders == nil)
		#expect(result.tracks?.count == 4)
	}
}

/// 연도 폴더 목록과 월·주차 폴더가 같은 달력을 쓴다. 기기 달력과 무관한 그레고리력, 시간대는 기기 설정을 따라간다.
@Suite struct ArchiveFolderCalendarTests {
	@Test func gregorianWithAutoupdatingTimeZone() {
		let calendar = Calendar.archiveFolder
		#expect(calendar.identifier == .gregorian)
		#expect(calendar.timeZone == TimeZone.autoupdatingCurrent)
	}
}
