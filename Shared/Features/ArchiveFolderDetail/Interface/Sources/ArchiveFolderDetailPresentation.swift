/// 폴더 상세를 띄우는 방식. 아카이브 탭에서는 쌓고, 통계 탭의 아티스트 폴더는 시트로 연다(ARC-024).
public enum ArchiveFolderDetailPresentation: Equatable, Sendable {
    case stack
    case sheet
}
