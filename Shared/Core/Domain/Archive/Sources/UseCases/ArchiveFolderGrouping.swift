import SharedCommonDomain

/// 아카이브 항목을 날짜·장르·별점으로 묶는 공통 계산. 날짜는 `calendar`가 기기 시간대로 바꾼 값을 쓴다.
struct ArchiveFolderGrouping: Sendable {
    let calendar: any ArchiveCalendar

    /// 그 연도 항목을 월(`03월`)로 묶는다. 날짜가 없는 항목은 빠진다.
    func monthFolders(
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
    func weekFolders(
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

    func matches(_ timestamp: Timestamp?, year: Int, month: Int, week: Int) -> Bool {
        guard let civil = timestamp.map(calendar.civilDate) else { return false }
        return civil.year == year && civil.month == month && civil.weekOfMonth == week
    }

    func year(_ timestamp: Timestamp) -> Int {
        calendar.civilDate(of: timestamp).year
    }

    /// 항목마다 키 여러 개(장르 등)를 낼 수 있다. 키별 항목 수.
    func grouped<Key: Hashable>(_ items: [ArchiveItem], keys: (ArchiveItem) -> [Key]) -> [(key: Key, count: Int)] {
        var counts: [Key: Int] = [:]
        for item in items {
            for key in Set(keys(item)) {
                counts[key, default: 0] += 1
            }
        }
        return counts.map { (key: $0.key, count: $0.value) }
    }

    func countText(_ count: Int) -> String { "\(count) 곡" }

    func twoDigits(_ value: Int) -> String { value < 10 ? "0\(value)" : "\(value)" }

    func stars(_ rating: Int) -> String {
        String(repeating: "★", count: rating) + String(repeating: "☆", count: max(0, 5 - rating))
    }
}
