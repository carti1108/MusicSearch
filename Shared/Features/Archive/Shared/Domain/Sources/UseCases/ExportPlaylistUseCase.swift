/// 항목들을 외부 음악 앱 플레이리스트로 내보내며 진행 상황을 흘려보낸다(ARC-011, ARC-012). 구현은 플랫폼(#43).
/// 스트림을 끝까지 읽지 않고 그만두면 내보내기를 취소한다(ARC-013).
@MainActor
public protocol ExportPlaylistUseCase: AnyObject {
    func execute(items: [ArchiveItem], playlistName: String) -> AsyncStream<ExportProgress>
}
