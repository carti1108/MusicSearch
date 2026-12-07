import MSDesignSystem
import SharedArchiveDomain
import SharedFeatureArchiveFolderInterface
import SwiftUI

/// ①-2 스마트 폴더(ARC-006). 탭 4개와 폴더 타일 격자.
public struct ArchiveFolderScreenView: View {
    let model: ScreenModel<ArchiveFolderViewState, ArchiveFolderViewAction>
    @State private var tab: FolderTab = .genre

    public var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: "스마트 폴더", leading: .back { model.send(.closeTapped) })
            Picker("폴더 종류", selection: $tab) {
                ForEach(FolderTab.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, DSSpacing.md)
            if let folders = model.state?.folders {
                let items = tab.folders(in: folders)
                if items.isEmpty {
                    DSEmptyState(icon: .folder, title: "폴더가 없어요").frame(maxHeight: .infinity)
                } else {
                    ScrollView {
                        FolderGrid(folders: items) { model.send(.folderTapped($0)) }
                            .padding(DSSpacing.md)
                    }
                }
            } else {
                LoadingScreen()
            }
        }
        .background(DSColor.backgroundBase.color)
        .onAppear { model.send(.appeared) }
    }
}
