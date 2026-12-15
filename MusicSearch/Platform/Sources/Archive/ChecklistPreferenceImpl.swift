import Foundation
import SharedArchiveDomain

/// 내 체크리스트(ID·이름·순서)를 UserDefaults에 JSON으로 저장한다(ARC-022). 읽을 수 없으면 저장값 없음으로 본다.
@MainActor
public final class ChecklistPreferenceImpl: ChecklistPreference {
    public static let storageKey = "archive.checklist"

    private struct StoredItem: Codable {
        let id: String
        let name: String
    }

    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public var storedChecklist: Checklist? {
        guard let data = defaults.data(forKey: Self.storageKey),
              let items = try? JSONDecoder().decode([StoredItem].self, from: data) else { return nil }
        return Checklist(items: items.map { ChecklistItem(id: ChecklistItemID($0.id), name: $0.name) })
    }

    public func store(_ checklist: Checklist) {
        let items = checklist.items.map { StoredItem(id: $0.id.rawValue, name: $0.name) }
        guard let data = try? JSONEncoder().encode(items) else { return }
        defaults.set(data, forKey: Self.storageKey)
    }
}
