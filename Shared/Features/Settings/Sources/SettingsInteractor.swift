import RIBs
import SharedArchiveDomain
import SharedCommonDomain
import SharedFeatureSettingsInterface

/// 화면 모드(SET-003), 음악 앱 선택(SET-002), 음악 앱 계정 연결·해제(SET-001), 내 체크리스트 열기(ARC-022).
final class SettingsInteractor: PresentableInteractor<any SettingsViewContract> {
    private let dependency: any SettingsDependency
    private weak var listener: (any SettingsListener)?
    private var viewState = SettingsViewState()
    /// 처음 상태는 기본값과 같아도 한 번 그린다. 그 전까지 화면은 불러오는 중이다.
    private var hasRendered = false

    init(presenter: any SettingsViewContract, dependency: any SettingsDependency, listener: any SettingsListener) {
        self.dependency = dependency
        self.listener = listener
        super.init(presenter: presenter)
    }

    override func didBecomeActive() {
        presenter.onAction = { [weak self] in self?.handle($0) }
    }

    override func willResignActive() {
        presenter.onAction = nil
    }

    private func handle(_ action: SettingsViewAction) {
        switch action {
        case .appeared:
            update {
                $0.selectedApp = dependency.fetchSelectedMusicAppUseCase.execute()
                $0.appearanceMode = dependency.fetchAppearanceModeUseCase.execute()
            }
            loadAccount()
        case .musicAppSelected(let app):
            dependency.saveSelectedMusicAppUseCase.execute(app)
            update { $0.selectedApp = app }
        case .appearanceSelected(let mode):
            dependency.saveAppearanceModeUseCase.execute(mode)
            update { $0.appearanceMode = mode }
        case .connectTapped:
            connect()
        case .disconnectTapped:
            dependency.disconnectMusicUseCase.execute()
            update { $0.account = .disconnected }
        case .checklistTapped:
            listener?.didTapMyChecklist()
        }
    }

    /// 연결 여부는 토큰으로 정하고, 닉네임은 받는 대로 덧붙인다. 닉네임을 못 받아도 연결됨이다.
    private func loadAccount() {
        guard dependency.checkMusicAuthorizationUseCase.execute() else {
            update { $0.account = .disconnected }
            return
        }
        if case .connected = viewState.account {} else { update { $0.account = .connected(name: nil) } }
        _ = try? task { [weak self] in
            guard let self else { return }
            let name = try? await dependency.fetchMusicAccountNameUseCase.execute()
            guard case .connected = viewState.account else { return }
            update { $0.account = .connected(name: Self.displayName(name ?? nil)) }
        }
    }

    private func connect() {
        guard viewState.account == .disconnected else { return }
        update { $0.account = .connecting }
        _ = try? task { [weak self] in
            guard let self else { return }
            do {
                try await dependency.authorizeMusicUseCase.execute()
            } catch {
                // 로그인을 취소하거나 실패하면 미연결 그대로 둔다(SET-001).
                update { $0.account = .disconnected }
                return
            }
            update { $0.account = .connected(name: nil) }
            loadAccount()
        }
    }

    private func update(_ change: (inout SettingsViewState) -> Void) {
        var next = viewState
        change(&next)
        guard next != viewState || !hasRendered else { return }
        hasRendered = true
        viewState = next
        presenter.render(next)
    }

    private static func displayName(_ name: String?) -> String? {
        guard let name, name.contains(where: { !$0.isWhitespace }) else { return nil }
        return name
    }
}
