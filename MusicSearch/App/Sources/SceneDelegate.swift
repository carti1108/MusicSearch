//
//  SceneDelegate.swift
//  MusicSearch
//
//  Created by Kiseok on 12/5/25.
//

import IOSPlatform
import IOSScreens
import MSInfrastructure
import MSUtil
import NetworkLayer
import os
import RIBsUIKit
import SharedAppRoot
import SwiftData
import UIKit

/// 앱 진입점. Shared `AppRoot`를 iOS 화면 팩토리와 iOS 포트로 시작한다(#43).
@MainActor
class SceneDelegate: UIResponder, UIWindowSceneDelegate {

	var window: UIWindow?
	private var appRoot: AppRoot<IOSViewFactory>?

	private static let logger = Logger(subsystem: "MusicSearch", category: "SceneDelegate")
	private static let fallbackBackendBaseURL = URL(string: "http://localhost:8080")!

	func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
		guard let windowScene = (scene as? UIWindowScene) else { return }

		guard let modelContainer = Self.makeModelContainer() else { return }
		#if DEBUG
		if MockArchiveSeed.isRequested {
			Task {
				await MockArchiveSeed.seedIfEmpty(modelContainer: modelContainer)
				start(windowScene: windowScene, modelContainer: modelContainer)
			}
			return
		}
		#endif
		start(windowScene: windowScene, modelContainer: modelContainer)
	}

	private func start(windowScene: UIWindowScene, modelContainer: ModelContainer) {
		let window = UIWindow(windowScene: windowScene)
		// 화면 모드(SET-003): 저장된 값을 먼저 적용하고, 설정에서 바꾸면 이 창에 바로 적용한다.
		let appearance = AppearancePreferenceImpl { [weak window] in window?.overrideUserInterfaceStyle = $0 }
		window.overrideUserInterfaceStyle = AppearancePreferenceImpl.interfaceStyle(for: appearance.mode)
		let appRoot = AppRoot(
			viewFactory: IOSViewFactory(),
			environment: Self.makeEnvironment(modelContainer: modelContainer, appearance: appearance)
		)
		appRoot.start(host: WindowViewHost(window: window))

		self.appRoot = appRoot
		self.window = window
	}

	func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
		guard let url = URLContexts.first?.url else { return }
		NotificationCenter.default.post(name: NSNotification.Name("SpotifyAuthCallback"), object: url)
	}

	private static func makeEnvironment(modelContainer: ModelContainer, appearance: AppearancePreferenceImpl) -> AppEnvironment {
		let networkManager = NetworkManager.shared
		return IOSAppEnvironment.make(
			modelContainer: modelContainer,
			backendBaseURL: backendBaseURL(),
			playlistExportService: SpotifyPlaylistExportService(networkManager: networkManager),
			authService: SpotifyAuthServiceImpl(
				networkManager: networkManager,
				keychainService: KeychainServiceImpl.shared,
				webAuthPresenter: UIKitWebAuthenticationPresenter(),
				keyValueStorage: UserDefaultsStorageService.shared
			),
			musicAppPreferenceRepository: MusicAppPreferenceRepositoryImpl(keyValueStorage: UserDefaultsStorageService.shared),
			appearancePreference: appearance
		)
	}

	/// 기기 저장소를 연다. 실패하면 기록을 남기고 메모리 저장소로 띄운다(기존 앱과 같은 동작).
	/// 메모리 저장소까지 실패하면 앱을 시작하지 않는다.
	private static func makeModelContainer() -> ModelContainer? {
		do {
			return try ArchiveModelContainer.make()
		} catch {
			logger.error("아카이브 저장소를 열지 못해 메모리 저장소로 시작합니다: \(error.localizedDescription, privacy: .public)")
		}
		do {
			return try ArchiveModelContainer.make(inMemory: true)
		} catch {
			logger.fault("메모리 아카이브 저장소도 열지 못해 앱을 시작하지 않습니다: \(error.localizedDescription, privacy: .public)")
			return nil
		}
	}

	/// Info.plist의 `BFF_BASE_URL`. 비었거나 잘못되면 기록을 남기고 로컬 서버 주소를 쓴다.
	private static func backendBaseURL() -> URL {
		let raw = Bundle.main.object(forInfoDictionaryKey: "BFF_BASE_URL") as? String ?? ""
		guard let url = URL(string: raw), url.scheme != nil else {
			logger.error("BFF_BASE_URL이 올바르지 않아 로컬 서버 주소를 씁니다")
			return fallbackBackendBaseURL
		}
		return url
	}
}
