/// 새 아카이브 항목 ID를 만든다. iOS는 UUID 문자열을 쓴다(ARC-003).
@MainActor
public protocol ArchiveItemIDGenerator: AnyObject {
    func makeID() -> ArchiveItemID
}
