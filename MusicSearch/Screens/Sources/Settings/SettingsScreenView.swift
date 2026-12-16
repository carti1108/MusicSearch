import MSDesignSystem
import SharedCommonDomain
import SharedFeatureSettingsInterface
import SwiftUI

/// 설정 탭. 화면 모드(SET-003), 내 체크리스트(ARC-022), 곡을 열 음악 앱(SET-002), Spotify 계정 연결(SET-001).
public struct SettingsScreenView: View {
    let model: ScreenModel<SettingsViewState, SettingsViewAction>

    public var body: some View {
        VStack(spacing: 0) {
            ScreenHeader(title: "설정")
            if let state = model.state {
                List {
                    appearanceSection(state.appearanceMode)
                    archiveSection
                    musicAppSection(state.selectedApp)
                    accountSection(state.account)
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
            } else {
                LoadingScreen()
            }
        }
        .background(DSColor.backgroundBase.color)
        .onAppear { model.send(.appeared) }
    }

    /// 화면 모드 분할 버튼(SET-003). 고르는 즉시 앱 전체에 적용된다.
    private func appearanceSection(_ selected: AppearanceMode) -> some View {
        Section {
            Picker("화면 모드", selection: Binding(get: { selected }, set: { model.send(.appearanceSelected($0)) })) {
                ForEach(AppearanceMode.allCases, id: \.self) { mode in
                    Text(SettingsDisplay.name(of: mode)).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .listRowBackground(DSColor.surfaceRaised.color)
        } header: {
            DSSectionHeader("화면")
        }
    }

    private var archiveSection: some View {
        Section {
            Button { model.send(.checklistTapped) } label: {
                HStack {
                    Text("내 체크리스트").dsTypography(DSTypography.bodyMd)
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(DSColor.textSecondary.color)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(DSColor.textPrimary.color)
            .listRowBackground(DSColor.surfaceRaised.color)
        } header: {
            DSSectionHeader("기록")
        }
    }

    private func musicAppSection(_ selected: MusicApp) -> some View {
        Section {
            ForEach(MusicApp.allCases, id: \.self) { app in
                Button { model.send(.musicAppSelected(app)) } label: {
                    HStack {
                        Text(SettingsDisplay.name(of: app)).dsTypography(DSTypography.bodyMd)
                        Spacer()
                        if app == selected {
                            DSIcon.check.image.foregroundStyle(DSColor.textPrimary.color)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(DSColor.textPrimary.color)
                .listRowBackground(DSColor.surfaceRaised.color)
                .accessibilityAddTraits(app == selected ? .isSelected : [])
            }
        } header: {
            DSSectionHeader("곡을 열 음악 앱")
        }
    }

    @ViewBuilder
    private func accountSection(_ account: SettingsAccount) -> some View {
        Section {
            switch account {
            case .disconnected:
                actionRow("Spotify 연결") { model.send(.connectTapped) }
            case .connecting:
                HStack {
                    Text("연결하는 중…").dsTypography(DSTypography.bodyMd)
                    Spacer()
                    ProgressView()
                }
                .foregroundStyle(DSColor.textSecondary.color)
                .listRowBackground(DSColor.surfaceRaised.color)
            case .connected:
                connectedRow(account)
                actionRow("연결 해제") { model.send(.disconnectTapped) }
            }
        } header: {
            DSSectionHeader("Spotify 계정")
        }
    }

    private func connectedRow(_ account: SettingsAccount) -> some View {
        HStack {
            Text(SettingsDisplay.accountTitle(account) ?? "")
                .dsTypography(DSTypography.bodyMd)
                .foregroundStyle(DSColor.textPrimary.color)
            Spacer()
            if let status = SettingsDisplay.accountStatus(account) {
                Text(status).dsTypography(DSTypography.bodySm).foregroundStyle(DSColor.textSecondary.color)
            }
        }
        .listRowBackground(DSColor.surfaceRaised.color)
        .accessibilityElement(children: .combine)
    }

    private func actionRow(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).dsTypography(DSTypography.bodyMd).frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(DSColor.textPrimary.color)
        .listRowBackground(DSColor.surfaceRaised.color)
    }
}
