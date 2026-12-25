import MSDesignSystem
import SharedPresentation
import SwiftUI

/// 30초 미리듣기 진행 시간 글자(COM-009).
enum PreviewClock {
    /// `지난 / -남은`. 남은 시간은 올려서 보인다. 0초가 될 때 끝난다.
    static func text(elapsed: Double, duration: Double) -> String {
        clock(Int(elapsed.rounded(.down))) + " / -" + clock(Int((duration - elapsed).rounded(.up)))
    }

    private static func clock(_ seconds: Int) -> String {
        let whole = max(seconds, 0)
        return "\(whole / 60):" + (whole % 60 < 10 ? "0" : "") + "\(whole % 60)"
    }
}

/// 곡 목록에서 곡 하나의 미리듣기 표시(COM-009).
struct TrackPreviewDisplay: Equatable {
    enum Indicator: Equatable {
        case play
        case loading
        case stop
    }

    let indicator: Indicator
    /// 재생 중일 때만 있다.
    let timeText: String?

    init<ID: Hashable>(_ preview: TrackPreview<ID>, of id: ID) {
        switch preview {
        case .loading(id):
            indicator = .loading
            timeText = nil
        case .playing(id, let elapsed):
            indicator = .stop
            timeText = PreviewClock.text(elapsed: elapsed, duration: TrackPreview<ID>.duration)
        case .idle, .loading, .playing:
            indicator = .play
            timeText = nil
        }
    }

    var accessibilityValue: String {
        switch indicator {
        case .play: ""
        case .loading: "불러오는 중"
        case .stop: "재생 중"
        }
    }

    var accessibilityHint: String {
        indicator == .play ? "30초 미리듣기" : "정지"
    }
}

/// 누르면 30초 미리듣기를 시작하거나 멈추는 곡 한 줄. 재생 중에는 둘째 줄에 진행 시간을 보인다.
struct PreviewTrackRow: View {
    let title: String
    let subtitle: String
    let artworkURL: String?
    var size: DSTrackRowSize = .regular
    let preview: TrackPreviewDisplay
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 0) {
                DSTrackRow(
                    title: title,
                    subtitle: preview.timeText ?? subtitle,
                    artwork: .remote(artworkURL.flatMap(URL.init(string:))),
                    size: size,
                    state: preview.indicator == .stop ? .playing : .default,
                    showsMore: false
                )
                indicator.frame(width: DSSize.touchTarget, height: DSSize.touchTarget)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(DSPressStyle(.highlight))
        .accessibilityLabel("\(title), \(subtitle)")
        .accessibilityValue(preview.accessibilityValue)
        .accessibilityHint(preview.accessibilityHint)
    }

    @ViewBuilder
    private var indicator: some View {
        switch preview.indicator {
        case .play: DSIcon.play.image.foregroundStyle(DSColor.textSecondary.color)
        case .loading: ProgressView()
        case .stop: DSIcon.pause.image.foregroundStyle(DSColor.accentTint.color)
        }
    }
}
