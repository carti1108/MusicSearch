//
//  ArchiveRepository+FolderContents.swift
//  MusicSearch
//

import Foundation

/// ARC-007: 연도 폴더 → 월 → 주차 → 곡 목록, 장르·별점은 바로 곡 목록.
/// 저장소는 곡만 돌려주면 되고, 폴더 나누기는 이 기본 구현이 한다.
extension ArchiveRepository {
	public func fetchFolderContents(for folderItem: FolderItem) async throws -> FolderContents {
		folderItem.type.contents(in: try await self.fetchArchivedTracks())
	}
}

extension Calendar {
	/// 보관함 연도·월·주차 폴더의 기준 달력. 연도 폴더 목록과 폴더 안 나누기가 함께 쓴다.
	/// 기기 달력 설정(일본 연호 등)과 무관하게 서력, 시간대는 기기 설정을 따라간다.
	public static var archiveFolder: Calendar {
		var calendar = Calendar(identifier: .gregorian)
		calendar.timeZone = .autoupdatingCurrent
		return calendar
	}
}

extension FolderType {
	fileprivate func contents(in tracks: [ArchivedTrack]) -> FolderContents {
		switch self {
		case .releaseYear(let year):
			FolderContents(folders: tracks.monthFolders(year: year, date: { $0.releaseDate }) {
				.releaseMonth(year: year, month: $0)
			})
		case .listenYear(let year):
			FolderContents(folders: tracks.monthFolders(year: year, date: { $0.listenDate }) {
				.listenMonth(year: year, month: $0)
			})
		case .releaseMonth(let year, let month):
			FolderContents(folders: tracks.weekFolders(year: year, month: month, date: { $0.releaseDate }) {
				.releaseWeek(year: year, month: month, week: $0)
			})
		case .listenMonth(let year, let month):
			FolderContents(folders: tracks.weekFolders(year: year, month: month, date: { $0.listenDate }) {
				.listenWeek(year: year, month: month, week: $0)
			})
		case .releaseWeek(let year, let month, let week):
			FolderContents(tracks: tracks.tracks(year: year, month: month, week: week, date: { $0.releaseDate }))
		case .listenWeek(let year, let month, let week):
			FolderContents(tracks: tracks.tracks(year: year, month: month, week: week, date: { $0.listenDate }))
		case .genre(let name):
			FolderContents(tracks: tracks.filter { $0.genres.contains(name) })
		case .rating(let value):
			FolderContents(tracks: tracks.filter { Int($0.rating) == value })
		case .custom:
			FolderContents(tracks: tracks)
		}
	}
}

extension Array where Element == ArchivedTrack {
	/// 그 연도 곡을 월(`03월`)로 묶는다. 날짜가 없는 곡은 빠진다.
	fileprivate func monthFolders(
		year: String,
		date: (ArchivedTrack) -> Date?,
		type: (String) -> FolderType
	) -> [FolderItem] {
		let months = self.compactMap { track -> String? in
			guard let key = date(track)?.folderKey, key.year == year else { return nil }
			return key.month
		}
		let counts = Dictionary(grouping: months, by: { $0 }).mapValues(\.count)
		return counts.keys.sorted().map { month in
			FolderItem(title: "\(month)월", subtitle: "\(counts[month] ?? 0) 곡", type: type(month))
		}
	}

	/// 그 연·월 곡을 월 안의 주차(`2주차`)로 묶는다.
	fileprivate func weekFolders(
		year: String,
		month: String,
		date: (ArchivedTrack) -> Date?,
		type: (String) -> FolderType
	) -> [FolderItem] {
		let weeks = self.compactMap { track -> Int? in
			guard let key = date(track)?.folderKey, key.year == year, key.month == month else { return nil }
			return key.week
		}
		let counts = Dictionary(grouping: weeks, by: { $0 }).mapValues(\.count)
		return counts.keys.sorted().map { week in
			FolderItem(title: "\(week)주차", subtitle: "\(counts[week] ?? 0) 곡", type: type("\(week)"))
		}
	}

	fileprivate func tracks(year: String, month: String, week: String, date: (ArchivedTrack) -> Date?) -> [ArchivedTrack] {
		self.filter { track in
			guard let key = date(track)?.folderKey else { return false }
			return key.year == year && key.month == month && "\(key.week)" == week
		}
	}
}

extension Date {
	/// 폴더 이름에 쓰는 연(`2026`)·월(`03`)·월 안의 주차
	fileprivate var folderKey: (year: String, month: String, week: Int) {
		let components = Calendar.archiveFolder.dateComponents([.year, .month, .weekOfMonth], from: self)
		return (
			year: "\(components.year ?? 0)",
			month: String(format: "%02d", components.month ?? 0),
			week: components.weekOfMonth ?? 0
		)
	}
}
