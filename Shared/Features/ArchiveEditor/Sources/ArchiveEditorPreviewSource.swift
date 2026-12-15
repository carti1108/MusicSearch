import SharedArchiveDomain
import SharedCommonDomain
import SharedSearchDomain

/// 기록 시트의 미리듣기 주소 찾기와 재생기(COM-009). 찾은 주소는 시트가 열려 있는 동안 제목·아티스트마다 기억한다.
@MainActor
final class ArchiveEditorPreviewSource {
    private let findPreviewURLUseCase: any FindPreviewURLUseCase
    private let player: any AudioPreviewPlayer
    /// 제목·아티스트 → 찾은 주소. 주소가 없던 곡도 nil로 기억해 다시 찾지 않는다.
    private var urls: [String: String?] = [:]

    init(findPreviewURLUseCase: any FindPreviewURLUseCase, player: any AudioPreviewPlayer) {
        self.findPreviewURLUseCase = findPreviewURLUseCase
        self.player = player
    }

    func url(for draft: ArchiveItemDraft) async -> String? {
        let key = "\(draft.title)\n\(draft.artist)"
        if let cached = urls[key] { return cached }
        let url = await findPreviewURLUseCase.execute(title: draft.title, artist: draft.artist)
        urls[key] = url
        return url
    }

    func play(url: String, draft: ArchiveItemDraft) -> AsyncStream<AudioPreviewEvent> {
        player.play(url: url, info: AudioPreviewInfo(title: draft.title, artist: draft.artist, artworkURL: draft.artworkURL))
    }

    func stop() {
        player.stop()
    }
}
