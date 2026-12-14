import MSDesignSystem
import SharedFeatureGenreMapInterface
import SharedGenreMapDomain
import SwiftUI

/// ③ 2D 장르 맵(MAP-001). 0건 안내, 모든 세부장르의 점 평면, 세부장르 시트. 늘 전체 맵을 보인다.
public struct GenreMapScreenView: View {
    let model: ScreenModel<GenreMapViewState, GenreMapViewAction>
    @State private var zoomRequest = GenreMapZoomRequest.none

    private var isSheetPresented: Binding<Bool> {
        Binding(
            get: { model.state?.sheet != nil },
            set: { if !$0 { model.send(.sheetDismissed) } }
        )
    }

    public var body: some View {
        VStack(spacing: DSSpacing.sm) {
            ScreenHeader(title: "지도")
            if let guide = model.state?.guide {
                Text(guide)
                    .dsTypography(DSTypography.bodySm)
                    .foregroundStyle(DSColor.textSecondary.color)
                    .padding(.horizontal, DSSpacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            content
        }
        .background(DSColor.backgroundBase.color)
        .onAppear { model.send(.appeared) }
        .sheet(isPresented: isSheetPresented) {
            if let sheet = model.state?.sheet {
                GenreMapSheetView(sheet: sheet, send: model.send)
                    .presentationDetents([.medium, .large])
                    .presentationContentInteraction(.scrolls)
                    .presentationBackgroundInteraction(.enabled(upThrough: .medium))
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if let state = model.state, let message = state.errorMessage, state.genres.isEmpty {
            DSEmptyState(icon: .info, title: message, actionTitle: "다시 시도") { model.send(.retryTapped) }
                .frame(maxHeight: .infinity)
        } else if let state = model.state, !(state.isLoading && state.genres.isEmpty) {
            GenreMapCanvas(
                content: mapContent(state),
                focusGenreID: state.focusGenreID,
                zoomRequest: zoomRequest,
                onTap: { model.send(.genreTapped(id: $0)) },
                onEmptyTap: { if state.sheet != nil { model.send(.sheetDismissed) } }
            )
            .ignoresSafeArea(edges: .bottom)
            .overlay(alignment: .bottomTrailing) { zoomButtons }
        } else {
            LoadingScreen()
        }
    }

    private func mapContent(_ state: GenreMapViewState) -> GenreMapContent {
        GenreMapContent(
            genres: state.genres,
            categoryCenters: state.categoryCenters,
            connections: state.connections,
            selectedGenreID: state.sheet?.genreID
        )
    }

    /// 한 손 조작과 VoiceOver를 위한 확대·축소 버튼.
    private var zoomButtons: some View {
        VStack(spacing: DSSpacing.xs) {
            DSIconButton(.plus, accessibilityLabel: "지도 확대") {
                zoomRequest = zoomRequest.next(factor: GenreMapZoomRequest.step)
            }
            DSIconButton(.minus, accessibilityLabel: "지도 축소") {
                zoomRequest = zoomRequest.next(factor: 1 / GenreMapZoomRequest.step)
            }
        }
        .padding(DSSpacing.md)
    }
}

private extension GenreMapSheet {
    var genreID: String {
        switch self {
        case .mine(let sheet): sheet.genreID
        case .unexplored(let sheet): sheet.genreID
        case .distant(let sheet): sheet.genreID
        }
    }
}
