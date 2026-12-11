/// 기록에 다는 자유 태그 규칙(ARC-017-A). 태그는 `#이름` 문자열로 저장한다.
public enum ArchiveTag {
    /// `#`를 뺀 최대 글자 수.
    public static let maxLength = 20
    private static let prefix = "#"

    /// 앞에 `#`를 하나 붙이고 공백·특수문자를 지운다. 한글·영문·숫자·`_`만 남기고 20자에서 자른다. 남는 글자가 없으면 nil.
    public static func normalized(_ raw: String) -> String? {
        let body = String(raw.filter(isAllowed).prefix(maxLength))
        return body.isEmpty ? nil : prefix + body
    }

    /// 영문 대소문자만 다르면 같은 태그다.
    public static func isSame(_ lhs: String, _ rhs: String) -> Bool {
        lhs.lowercased() == rhs.lowercased()
    }

    /// 정규화해 뒤에 붙인다. 같은 태그가 이미 있거나 남는 글자가 없으면 그대로 돌려준다.
    public static func adding(_ raw: String, to tags: [String]) -> [String] {
        guard let tag = normalized(raw), !tags.contains(where: { isSame($0, tag) }) else { return tags }
        return tags + [tag]
    }

    /// 기록들의 태그를 대소문자 없이 모아 많이 쓴 순(같으면 이름순)으로 센다. 표기는 처음 본 것을 쓴다.
    public static func counts(in items: [ArchiveItem]) -> [ArchiveTagCount] {
        var names: [String: String] = [:]
        var counts: [String: Int] = [:]
        for item in items {
            for key in Set(item.tags.map { $0.lowercased() }) {
                if names[key] == nil, let name = item.tags.first(where: { $0.lowercased() == key }) { names[key] = name }
                counts[key, default: 0] += 1
            }
        }
        return counts
            .map { ArchiveTagCount(name: names[$0.key] ?? $0.key, count: $0.value) }
            .sorted { $0.count != $1.count ? $0.count > $1.count : $0.name < $1.name }
    }

    private static func isAllowed(_ character: Character) -> Bool {
        character == "_" || character.isLetter || character.isNumber
    }
}

/// 태그 하나와 그 태그가 달린 기록 수.
public struct ArchiveTagCount: Equatable, Sendable {
    public let name: String
    public let count: Int

    public init(name: String, count: Int) {
        self.name = name
        self.count = count
    }
}
