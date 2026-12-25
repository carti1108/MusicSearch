import SharedCommonDomain

extension Array where Element == ArchiveItem {
    /// 폴더의 곡 목록을 공유할 글(ARC-011). 기록마다 `제목 - 아티스트 링크` 한 줄이고, 링크는 ARC-023 규칙을 따른다.
    /// 공유할 기록이 없으면 `nil`이다.
    public func shareText(linkingTo service: ListenService) -> String? {
        let lines = compactMap { item in
            service.listenLink(for: item.listenTarget).map { "\(item.title) - \(item.artist) \($0.url)" }
        }
        return lines.isEmpty ? nil : lines.joined(separator: "\n")
    }
}
