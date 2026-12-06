/// 내보내지 못한 항목 하나.
public struct ExportFailure: Equatable, Sendable {
    public let itemID: ArchiveItemID?
    public let error: ExportError

    public init(itemID: ArchiveItemID?, error: ExportError) {
        self.itemID = itemID
        self.error = error
    }
}
