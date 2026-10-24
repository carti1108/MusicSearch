import SwiftUI

public enum DSLoadingKind: Sendable {
    case inline
    case fullscreen
}

/// 로딩 스피너. fullscreen은 화면을 반투명하게 덮고 VoiceOver로 공지한다.
public struct DSLoadingIndicator: View {
    public static let accessibilityLabel = "불러오는 중"
    static let fullscreenDimOpacity: Double = 0.6

    private let kind: DSLoadingKind

    public init(kind: DSLoadingKind = .inline) {
        self.kind = kind
    }

    public var body: some View {
        switch kind {
        case .inline:
            spinner
                .controlSize(.regular)
                .padding(DSSpacing.md)
        case .fullscreen:
            ZStack {
                DSColor.backgroundBase.color
                    .opacity(Self.fullscreenDimOpacity)
                    .ignoresSafeArea()
                spinner
                    .controlSize(.large)
            }
            .onAppear {
                AccessibilityNotification.Announcement(Self.accessibilityLabel).post()
            }
        }
    }

    private var spinner: some View {
        ProgressView()
            .tint(DSColor.textSecondary.color)
            .accessibilityLabel(Self.accessibilityLabel)
    }
}
