import MSDesignSystem
import SharedArchiveDomain
import SharedFeatureArchiveFolderDetailInterface
import SwiftUI

/// ①-3 폴더 상세(ARC-007, ARC-011~014). 하위 폴더 또는 항목 목록, 내보내기(Spotify·목록 공유).
public struct ArchiveFolderDetailScreenView: View {
    let model: ScreenModel<ArchiveFolderDetailViewState, ArchiveFolderDetailViewAction>
    /// 시트로 띄우면 왼쪽 버튼이 닫기다(ARC-024).
    var isSheet = false

    public var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(
                title: model.state?.title ?? "",
                leading: isSheet ? .close { model.send(.closeTapped) } : .back { model.send(.closeTapped) }
            ) {
                if let state = model.state, state.items?.isEmpty == false {
                    exportMenu(shareText: state.shareText)
                }
            }
            if let state = model.state {
                content(state)
            } else {
                LoadingScreen()
            }
        }
        .background(DSColor.backgroundBase.color)
        .overlay { exportOverlay }
        .onAppear { model.send(.appeared) }
        .alert(
            model.state?.alert?.title ?? "",
            isPresented: Binding(get: { model.state?.alert != nil }, set: { _ in }),
            presenting: model.state?.alert
        ) { alert in
            if let cancelTitle = alert.cancelTitle {
                Button(cancelTitle, role: .cancel) { model.send(.alertCancelled) }
            }
            Button(alert.confirmTitle) { model.send(.alertConfirmed) }
        } message: { alert in
            Text(alert.message)
        }
    }

    /// 내보내기 방식 고르기(ARC-011). 목록 공유는 계정 없이 시스템 공유 시트로 보낸다.
    private func exportMenu(shareText: String?) -> some View {
        Menu {
            Button("Spotify", systemImage: "music.note.list") { model.send(.exportTapped) }
            if let shareText {
                ShareLink("목록 공유", item: shareText)
            }
        } label: {
            Text("내보내기")
                .dsTypography(DSTypography.titleMd)
                .foregroundStyle(DSColor.textPrimary.color)
                .padding(.horizontal, DSSpacing.md)
                .frame(minHeight: DSSize.touchTarget)
                .dsGlassBackground()
        }
    }

    @ViewBuilder
    private func content(_ state: ArchiveFolderDetailViewState) -> some View {
        if let folders = state.folders {
            ScrollView {
                FolderGrid(folders: folders) { model.send(.folderTapped($0)) }
                    .padding(DSSpacing.md)
            }
        } else if let items = state.items {
            List(items) { item in
                Button { model.send(.itemTapped(id: item.id)) } label: { ArchiveItemRow(item: item) }
                    .buttonStyle(DSPressStyle(.highlight))
                    .plainListRow()
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    /// 내보내는 동안 화면 터치를 막고 진행 건수를 보인다(ARC-013).
    @ViewBuilder
    private var exportOverlay: some View {
        if let text = model.state?.export.progressText {
            ZStack {
                Color.black.opacity(0.6).ignoresSafeArea()
                VStack(spacing: DSSpacing.sm) {
                    DSLoadingIndicator()
                    Text(text).dsTypography(DSTypography.bodyMd).foregroundStyle(DSColor.textPrimary.color)
                    DSButton("취소", kind: .secondary) { model.send(.closeTapped) }
                }
            }
        }
    }
}
