/// 체크 항목 ID(ARC-022). 기록에는 이름 대신 이 ID를 저장해서 이름을 바꿔도 체크가 따라간다.
public struct ChecklistItemID: RawRepresentable, Hashable, Sendable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    public init(_ rawValue: String) {
        self.rawValue = rawValue
    }

    public static let intro = ChecklistItemID("intro")
    public static let untilOneMinute = ChecklistItemID("untilOneMinute")
    public static let untilEnd = ChecklistItemID("untilEnd")
}

public struct ChecklistItem: Equatable, Identifiable, Sendable {
    public let id: ChecklistItemID
    public let name: String

    public init(id: ChecklistItemID, name: String) {
        self.id = id
        self.name = name
    }
}

public enum ChecklistError: Error, Equatable, Sendable {
    case emptyName
    case nameTooLong
    case duplicateName
}

/// 내 체크리스트(ARC-022). 개수 제한은 없고, 이름은 앞뒤 공백을 뺀 1~20자이며 대소문자·공백만 다른 이름은 막는다.
public struct Checklist: Equatable, Sendable {
    public static let nameLimit = 20

    /// 처음 설치했을 때의 목록.
    public static let standard = Checklist(items: [
        ChecklistItem(id: .intro, name: "인트로"),
        ChecklistItem(id: .untilOneMinute, name: "1분까지"),
        ChecklistItem(id: .untilEnd, name: "끝까지"),
    ])

    public let items: [ChecklistItem]

    public init(items: [ChecklistItem]) {
        self.items = items
    }

    public func adding(name: String, id: ChecklistItemID) throws(ChecklistError) -> Checklist {
        let name = try validatedName(name, excluding: nil)
        return Checklist(items: items + [ChecklistItem(id: id, name: name)])
    }

    public func renaming(_ id: ChecklistItemID, to name: String) throws(ChecklistError) -> Checklist {
        let name = try validatedName(name, excluding: id)
        return Checklist(items: items.map { $0.id == id ? ChecklistItem(id: id, name: name) : $0 })
    }

    /// `from` 자리의 항목을 빼서 `to` 자리에 넣는다. 범위를 벗어나면 그대로 둔다.
    public func moving(from source: Int, to destination: Int) -> Checklist {
        guard items.indices.contains(source), items.indices.contains(destination) else { return self }
        var reordered = items
        reordered.insert(reordered.remove(at: source), at: destination)
        return Checklist(items: reordered)
    }

    public func removing(_ id: ChecklistItemID) -> Checklist {
        Checklist(items: items.filter { $0.id != id })
    }

    /// 지운 항목의 ID는 보이지도, 필터에 걸리지도 않는다.
    public func keepingKnown(_ ids: Set<ChecklistItemID>) -> Set<ChecklistItemID> {
        ids.filter { id in items.contains { $0.id == id } }
    }

    /// 저장할 수 있는 이름인지 미리 본다. 막을 이유가 없으면 nil.
    public func nameError(for name: String, excluding id: ChecklistItemID? = nil) -> ChecklistError? {
        do {
            _ = try validatedName(name, excluding: id)
            return nil
        } catch {
            return error
        }
    }

    private func validatedName(_ raw: String, excluding id: ChecklistItemID?) throws(ChecklistError) -> String {
        let name = Self.trimmed(raw)
        guard !name.isEmpty else { throw .emptyName }
        guard name.count <= Self.nameLimit else { throw .nameTooLong }
        let key = Self.comparisonKey(name)
        guard !items.contains(where: { $0.id != id && Self.comparisonKey($0.name) == key }) else {
            throw .duplicateName
        }
        return name
    }

    private static func trimmed(_ text: String) -> String {
        String(text.drop(while: \.isWhitespace).reversed().drop(while: \.isWhitespace).reversed())
    }

    private static func comparisonKey(_ name: String) -> String {
        name.lowercased().filter { !$0.isWhitespace }
    }
}
