import SharedFeatureArchiveEditorInterface

/// 기록 시트 미리듣기 버튼 글자와 진행 시간(COM-009).
struct ArchiveEditorPreviewDisplay: Equatable {
    let title: String
    /// 재생 중일 때 `지난 / -남은`.
    let timeText: String?
    let isEnabled: Bool

    init(_ preview: ArchiveEditorPreview) {
        switch preview {
        case .idle:
            title = "30초 미리듣기"
            timeText = nil
            isEnabled = true
        case .loading:
            title = "불러오는 중"
            timeText = nil
            isEnabled = false
        case .playing(let elapsed):
            title = "정지"
            timeText = Self.timeText(elapsed: elapsed, duration: ArchiveEditorViewState.previewDuration)
            isEnabled = true
        }
    }

    /// 남은 시간은 올려서 보인다. 0초가 될 때 끝난다.
    private static func timeText(elapsed: Double, duration: Double) -> String {
        clock(Int(elapsed.rounded(.down))) + " / -" + clock(Int((duration - elapsed).rounded(.up)))
    }

    private static func clock(_ seconds: Int) -> String {
        let whole = max(seconds, 0)
        return "\(whole / 60):" + (whole % 60 < 10 ? "0" : "") + "\(whole % 60)"
    }
}
