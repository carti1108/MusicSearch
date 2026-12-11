import MSDesignSystem
import SharedCrateDomain
import SharedFeatureGenreCrateInterface
import SwiftUI

/// 세부장르 크레이트(MAP-002). 지도 시트의 들어보기·More로 열린다.
/// 커버를 넘겨 보고, 아래 글래스 패널에서 30초 미리듣기(COM-009)와 하트 저장을 한다.
public struct GenreCrateScreenView: View {
    let model: ScreenModel<GenreCrateViewState, GenreCrateViewAction>

    public var body: some View {
        NavigationStack {
            Group {
                if let state = model.state {
                    content(state)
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
    private func content(_ state: GenreCrateViewState) -> some View {
        switch GenreCrateContent(state) {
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
            GenreCrateCoverFlow(tracks: tracks, state: state, send: model.send)
        }
    }
}
