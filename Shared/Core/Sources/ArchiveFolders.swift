/// 스마트 폴더 종류(ARC-006, ARC-007).
public enum FolderType: Hashable, Sendable {
    case custom
    case releaseYear(Int)
    case listenYear(Int)
    case releaseMonth(year: Int, month: Int)
    case listenMonth(year: Int, month: Int)
    case releaseWeek(year: Int, month: Int, week: Int)
    case listenWeek(year: Int, month: Int, week: Int)
    case genre(id: String)
    case rating(Int)
}

public struct FolderItem: Hashable, Identifiable, Sendable {
    public let title: String
    public let subtitle: String
    public let type: FolderType

    public var id: FolderType { type }

    public init(title: String, subtitle: String, type: FolderType) {
        self.title = title
        self.subtitle = subtitle
        self.type = type
    }
}

/// 폴더를 열었을 때 내용. 하위 폴더 또는 항목 목록 중 하나다.
public struct FolderContents: Equatable, Sendable {
    public let folders: [FolderItem]?
    public let items: [ArchiveItem]?

    public init(folders: [FolderItem]? = nil, items: [ArchiveItem]? = nil) {
        self.folders = folders
        self.items = items
    }
}

/// 폴더 화면 탭별 최상위 폴더.
public struct SmartFolders: Equatable, Sendable {
    public let releaseYear: [FolderItem]
    public let listenYear: [FolderItem]
    public let genre: [FolderItem]
    public let rating: [FolderItem]
}

/// 아카이브 항목을 스마트 폴더로 나눈다. 날짜는 `calendar`가 기기 시간대로 바꾼 값을 쓴다.
public struct ArchiveFolders: Sendable {
    private let calendar: any ArchiveCalendar

    public init(calendar: any ArchiveCalendar) {
        self.calendar = calendar
    }

    public func smartFolders(for items: [ArchiveItem]) -> SmartFolders {
        SmartFolders(
            releaseYear: grouped(items, keys: { $0.releaseDate.map { [year($0)] } ?? [] })
                .sorted { $0.key > $1.key }
                .map { FolderItem(title: "\($0.key)년 발매", subtitle: countText($0.count), type: .releaseYear($0.key)) },
            listenYear: grouped(items, keys: { [year($0.listenDate)] })
                .sorted { $0.key > $1.key }
                .map { FolderItem(title: "\($0.key)년 청취", subtitle: countText($0.count), type: .listenYear($0.key)) },
            genre: grouped(items, keys: \.genreIDs)
                .sorted { $0.key < $1.key }
                .map { FolderItem(title: $0.key, subtitle: countText($0.count), type: .genre(id: $0.key)) },
            rating: grouped(items, keys: { [Int($0.rating)] })
                .sorted { $0.key > $1.key }
                .map { FolderItem(title: stars($0.key), subtitle: countText($0.count), type: .rating($0.key)) }
        )
    }

    public func contents(of type: FolderType, in items: [ArchiveItem]) -> FolderContents {
        switch type {
        case .releaseYear(let year):
            FolderContents(folders: monthFolders(items, year: year, date: \.releaseDate) { .releaseMonth(year: year, month: $0) })
        case .listenYear(let year):
            FolderContents(folders: monthFolders(items, year: year, date: { $0.listenDate }) { .listenMonth(year: year, month: $0) })
        case .releaseMonth(let year, let month):
            FolderContents(folders: weekFolders(items, year: year, month: month, date: \.releaseDate) {
                .releaseWeek(year: year, month: month, week: $0)
            })
        case .listenMonth(let year, let month):
            FolderContents(folders: weekFolders(items, year: year, month: month, date: { $0.listenDate }) {
                .listenWeek(year: year, month: month, week: $0)
            })
        case .releaseWeek(let year, let month, let week):
            FolderContents(items: items.filter { matches($0.releaseDate, year: year, month: month, week: week) })
        case .listenWeek(let year, let month, let week):
            FolderContents(items: items.filter { matches($0.listenDate, year: year, month: month, week: week) })
        case .genre(let id):
            FolderContents(items: items.filter { $0.genreIDs.contains(id) })
        case .rating(let value):
            FolderContents(items: items.filter { Int($0.rating) == value })
        case .custom:
            FolderContents(items: items)
        }
    }

    // MARK: - 나누기

    /// 그 연도 항목을 월(`03월`)로 묶는다. 날짜가 없는 항목은 빠진다.
    private func monthFolders(
        _ items: [ArchiveItem],
        year: Int,
        date: (ArchiveItem) -> Timestamp?,
        type: (Int) -> FolderType
    ) -> [FolderItem] {
        grouped(items) { item in
            guard let civil = date(item).map(calendar.civilDate), civil.year == year else { return [] }
            return [civil.month]
        }
        .sorted { $0.key < $1.key }
        .map { FolderItem(title: "\(twoDigits($0.key))월", subtitle: countText($0.count), type: type($0.key)) }
    }

    /// 그 연·월 항목을 주차(`2주차`)로 묶는다.
    private func weekFolders(
        _ items: [ArchiveItem],
        year: Int,
        month: Int,
        date: (ArchiveItem) -> Timestamp?,
        type: (Int) -> FolderType
    ) -> [FolderItem] {
        grouped(items) { item in
            guard let civil = date(item).map(calendar.civilDate), civil.year == year, civil.month == month else { return [] }
            return [civil.weekOfMonth]
        }
        .sorted { $0.key < $1.key }
        .map { FolderItem(title: "\($0.key)주차", subtitle: countText($0.count), type: type($0.key)) }
    }

    private func matches(_ timestamp: Timestamp?, year: Int, month: Int, week: Int) -> Bool {
        guard let civil = timestamp.map(calendar.civilDate) else { return false }
        return civil.year == year && civil.month == month && civil.weekOfMonth == week
    }

    private func year(_ timestamp: Timestamp) -> Int {
        calendar.civilDate(of: timestamp).year
    }

    /// 항목마다 키 여러 개(장르 등)를 낼 수 있다. 키별 항목 수.
    private func grouped<Key: Hashable>(_ items: [ArchiveItem], keys: (ArchiveItem) -> [Key]) -> [(key: Key, count: Int)] {
        var counts: [Key: Int] = [:]
        for item in items {
            for key in Set(keys(item)) {
                counts[key, default: 0] += 1
            }
        }
        return counts.map { (key: $0.key, count: $0.value) }
    }
}

// MARK: - 표시 문자열

private func countText(_ count: Int) -> String { "\(count) 곡" }

private func twoDigits(_ value: Int) -> String { value < 10 ? "0\(value)" : "\(value)" }

private func stars(_ rating: Int) -> String {
    String(repeating: "★", count: rating) + String(repeating: "☆", count: max(0, 5 - rating))
}
