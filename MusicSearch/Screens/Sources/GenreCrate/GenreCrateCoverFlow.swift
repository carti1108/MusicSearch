import MSDesignSystem
import SharedCrateDomain
import SwiftUI

/// 크레이트 곡 화면: 커버 캐러셀, 가운데 곡의 흐린 배경, 아래 글래스 패널(MAP-002).
struct GenreCrateCoverFlow: View {
    let tracks: [CrateTrack]
    let likedIDs: Set<String>
    let onLike: (String) -> Void

    @State private var centeredID: String?
    /// 재생 버튼 모양만 바꾼다. 실제 30초 청음(COM-009)은 PR3에서 오디오 상태로 바꾼다(#45).
    @State private var isPlaying = false

    /// 1:1 커버 한 변. 제목·아티스트는 아래 패널에 둔다.
    private static let coverSide: CGFloat = 300
    private static let backdropFade: Animation = .easeInOut(duration: 0.5)

    private var current: CrateTrack? {
        tracks.first { $0.id == centeredID } ?? tracks.first
    }

    var body: some View {
        VStack(spacing: DSSpacing.lg) {
            CoverCarousel(
                items: tracks,
                centeredID: $centeredID,
                cardSize: CGSize(width: Self.coverSide, height: Self.coverSide),
                card: { track in
                    DSArtwork(.remote(track.crateCoverURL), size: .large(Self.coverSide))
                        .accessibilityLabel("\(track.title), \(track.artist)")
                },
                onSelect: { centeredID = $0 }
            )
            .frame(height: Self.coverSide)
            .padding(.top, DSSpacing.md)
            Spacer(minLength: DSSpacing.lg)
            if let current {
                GenreCrateControlPanel(
                    track: current,
                    isLiked: likedIDs.contains(current.id),
                    isPlaying: isPlaying,
                    previousID: tracks.crateTrackID(from: current.id, by: -1),
                    nextID: tracks.crateTrackID(from: current.id, by: 1),
                    onLike: { onLike(current.id) },
                    onMove: { centeredID = $0 },
                    onPlay: { isPlaying.toggle() }
                )
                .padding(.horizontal, DSSpacing.lg)
                .padding(.bottom, DSSpacing.xl)
            }
        }
        .padding(.vertical, DSSpacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { backdrop }
        .animation(Self.backdropFade, value: current?.id)
    }

    private var backdrop: some View {
        ZStack {
            if let current {
                DSBlurredBackdrop(.artwork(.remote(current.crateCoverURL)), style: .glass)
                    .id(current.id)
                    .transition(.opacity)
            }
        }
        .ignoresSafeArea()
    }
}

/// 커버 아래 글래스 패널: 제목·아티스트, 컨트롤 줄(하트 · 이전 · 다음).
/// 글래스가 배경 밝기를 따라가므로 글자·아이콘은 `.primary`/`.secondary`로 글래스를 따른다.
private struct GenreCrateControlPanel: View {
    let track: CrateTrack
    let isLiked: Bool
    let isPlaying: Bool
    let previousID: String?
    let nextID: String?
    let onLike: () -> Void
    let onMove: (String) -> Void
    let onPlay: () -> Void

    private static let iconSize: CGFloat = 24
    private static let tapTargetSide: CGFloat = 44
    private static let disabledOpacity: Double = 0.3
    private static let playButtonSide: CGFloat = 56

    @Environment(\.openURL) private var openURL

    /// 30초 청음(COM-009)은 오디오 모듈과 함께 붙인다(#45). 그때까지 누르면 모양만 바뀐다.
    private var playButton: some View {
        Button(action: onPlay) {
            (isPlaying ? DSIcon.pause : DSIcon.play).image
                .font(.system(size: Self.iconSize))
                .foregroundStyle(DSColor.backgroundBase.color)
                .frame(width: Self.playButtonSide, height: Self.playButtonSide)
                .background(DSColor.textPrimary.color, in: Circle())
                .environment(\.colorScheme, .light)
        }
        .buttonStyle(DSPressStyle())
        .accessibilityLabel(isPlaying ? "정지" : "30초 듣기")
    }

    var body: some View {
        VStack(spacing: DSSpacing.md) {
            VStack(spacing: DSSpacing.xxs) {
                Text(track.title)
                    .dsTypography(DSTypography.titleMd)
                Text(track.artist)
                    .dsTypography(DSTypography.bodySm)
                    .foregroundStyle(.secondary)
            }
            .lineLimit(1)
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            HStack {
                iconButton(isLiked ? .heartFill : .heart, label: isLiked ? "아카이브에서 빼기" : "아카이브에 담기", action: onLike)
                Spacer()
                moveButton(.previous, to: previousID, label: "이전 곡")
                Spacer()
                playButton
                Spacer()
                moveButton(.next, to: nextID, label: "다음 곡")
                Spacer()
                iconButton(.openExternal, label: "음악 앱에서 열기") {
                    if let url = track.crateExternalURL { openURL(url) }
                }
                .disabled(track.crateExternalURL == nil)
                .opacity(track.crateExternalURL == nil ? Self.disabledOpacity : 1)
            }
        }
        .foregroundStyle(.primary)
        .padding(.horizontal, DSSpacing.lg)
        .padding(.vertical, DSSpacing.md)
        .modifier(PanelGlass())
        .sensoryFeedback(.selection, trigger: isLiked)
    }

    private func moveButton(_ icon: DSIcon, to id: String?, label: String) -> some View {
        iconButton(icon, label: label) { if let id { onMove(id) } }
            .disabled(id == nil)
            .opacity(id == nil ? Self.disabledOpacity : 1)
    }

    private func iconButton(_ icon: DSIcon, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            icon.image
                .font(.system(size: Self.iconSize))
                .frame(width: Self.tapTargetSide, height: Self.tapTargetSide)
        }
        .buttonStyle(DSPressStyle())
        .accessibilityLabel(label)
    }
}

/// 패널용 둥근 사각 글래스. DS 글래스(`dsGlassBackground`)는 캡슐뿐이다.
private struct PanelGlass: ViewModifier {
    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: DSRadius.xl, style: .continuous)
        if #available(iOS 26.0, *) {
            content.glassEffect(.regular, in: shape)
        } else {
            content.background(.ultraThinMaterial, in: shape)
        }
    }
}
