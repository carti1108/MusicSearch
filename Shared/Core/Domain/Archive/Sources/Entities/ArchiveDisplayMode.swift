/// 아카이브 홈 보기 방식(ARC-021). 원시 값은 기기에 저장하는 값이다.
public enum ArchiveDisplayMode: String, CaseIterable, Sendable {
    case carousel
    case list
    case grid
}
