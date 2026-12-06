import SharedArchiveDomain

public enum ArchiveFolderViewAction: Equatable, Sendable {
    case appeared
    case folderTapped(FolderType)
    case closeTapped
}
