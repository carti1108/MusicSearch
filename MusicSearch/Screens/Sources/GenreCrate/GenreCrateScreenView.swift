import MSDesignSystem
import SharedCrateDomain
import SharedFeatureGenreCrateInterface
import SwiftUI

/// 세부장르 크레이트(MAP-002). 지도 시트의 들어보기·More로 열린다.
/// 커버를 넘겨 보고, 아래 글래스 패널의 하트로 곡 기록을 바로 저장한다.
/// 30초 청음(재생 버튼·진행 바)과 외부 앱 열기는 오디오 모듈과 함께 붙인다(#45).
public struct GenreCrateScreenView: View {
    let model: ScreenModel<GenreCrateViewState, GenreCrateViewAction>

    public var body: some View {
        NavigationStack {
            Group {
                if let state = model.state {
                    content(GenreCrateContent(state), likedIDs: state.likedTrackIDs)
                } else {
                    LoadingScreen()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle(model.state?.genreName ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { model.send(.closeTapped) } label: { DSIcon.close.image }
                        .accessibilityLabel("닫기")
                }
            }
        }
        .tint(DSColor.accentTint.color)
        .onAppear { model.send(.appeared) }
    }

    @ViewBuilder
    private func content(_ content: GenreCrateContent, likedIDs: Set<String>) -> some View {
        switch content {
        case .loading:
            LoadingScreen()
                .background(DSColor.backgroundBase.color)
        case .message(let message, let isRetryAvailable):
            Group {
                if isRetryAvailable {
                    DSEmptyState(icon: .info, title: message, actionTitle: "다시 시도") { model.send(.retryTapped) }
                } else {
                    DSEmptyState(icon: .note, title: message)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(DSColor.backgroundBase.color)
        case .tracks(let tracks):
            GenreCrateCoverFlow(tracks: tracks, likedIDs: likedIDs) { model.send(.likeTapped(id: $0)) }
        }
    }
}
