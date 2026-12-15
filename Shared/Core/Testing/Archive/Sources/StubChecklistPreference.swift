import SharedArchiveDomain

@MainActor
public final class StubChecklistPreference: ChecklistPreference {
    public private(set) var storedChecklist: Checklist?

    public init(storedChecklist: Checklist? = nil) {
        self.storedChecklist = storedChecklist
    }

    public func store(_ checklist: Checklist) {
        storedChecklist = checklist
    }
}
