//
//  SettingsFeatureTests.swift
//  MusicSearch
//
//  Created by Kiseok on 6/23/26.
//

import Foundation
import Testing
import ComposableArchitecture
import MSDomain
import MSTesting
@testable import FeatureSettings

@MainActor
struct SettingsFeatureTests {
    @Test func testOnAppearWithToken() async {
        let mockFetch = MockFetchUserProfileUseCase(profile: ("Test User", nil))
        let mockGet = MockGetMusicAccessTokenUseCase(token: "token")
        let mockAuth = MockAuthorizeMusicUseCase()
        let mockDisconnect = MockDisconnectMusicUseCase()

        let store = TestStore(initialState: SettingsFeature.State()) {
            SettingsFeature(getMusicAccessTokenUseCase: mockGet, authorizeMusicUseCase: mockAuth, disconnectMusicUseCase: mockDisconnect, fetchUserProfileUseCase: mockFetch, musicAppPreferenceRepository: MockMusicAppPreferenceRepository())
        }

        await store.send(.onAppear)
        await store.receive(\.fetchProfileResponse.success) {
            $0.spotifyState = .connected(name: "Test User", imageURL: nil)
        }
    }

    @Test func testOnAppearWithoutToken() async {
        let mockFetch = MockFetchUserProfileUseCase(profile: nil)
        let mockGet = MockGetMusicAccessTokenUseCase(token: nil)
        let mockAuth = MockAuthorizeMusicUseCase()
        let mockDisconnect = MockDisconnectMusicUseCase()

        let store = TestStore(initialState: SettingsFeature.State()) {
            SettingsFeature(getMusicAccessTokenUseCase: mockGet, authorizeMusicUseCase: mockAuth, disconnectMusicUseCase: mockDisconnect, fetchUserProfileUseCase: mockFetch, musicAppPreferenceRepository: MockMusicAppPreferenceRepository())
        }

        await store.send(.onAppear)
        await store.receive(\.fetchProfileResponse.success)
    }

    @Test func testLoginTapped() async {
        let mockFetch = MockFetchUserProfileUseCase(profile: ("Test User", nil))
        let mockGet = MockGetMusicAccessTokenUseCase(token: nil)
        let mockAuth = MockAuthorizeMusicUseCase()
        let mockDisconnect = MockDisconnectMusicUseCase()

        let store = TestStore(initialState: SettingsFeature.State()) {
            SettingsFeature(getMusicAccessTokenUseCase: mockGet, authorizeMusicUseCase: mockAuth, disconnectMusicUseCase: mockDisconnect, fetchUserProfileUseCase: mockFetch, musicAppPreferenceRepository: MockMusicAppPreferenceRepository())
        }
        store.exhaustivity = .off

        mockGet.token = "token"
        await store.send(.loginTapped)

        await store.receive(\.fetchProfileResponse.success) {
            $0.spotifyState = .connected(name: "Test User", imageURL: nil)
        }
    }

    @Test func testDisconnectTapped() async {
        let mockFetch = MockFetchUserProfileUseCase(profile: nil)
        let mockGet = MockGetMusicAccessTokenUseCase(token: "token")
        let mockAuth = MockAuthorizeMusicUseCase()
        let mockDisconnect = MockDisconnectMusicUseCase()

        var state = SettingsFeature.State()
        state.spotifyState = .connected(name: "Test User", imageURL: nil)

        let store = TestStore(initialState: state) {
            SettingsFeature(getMusicAccessTokenUseCase: mockGet, authorizeMusicUseCase: mockAuth, disconnectMusicUseCase: mockDisconnect, fetchUserProfileUseCase: mockFetch, musicAppPreferenceRepository: MockMusicAppPreferenceRepository())
        }

        await store.send(.disconnectTapped) {
            $0.spotifyState = .disconnected
        }
        #expect(mockDisconnect.disconnectCalled)
    }

    @Test("화면이 나타나면 저장된 음악 앱을 보여 준다 (SET-002)")
    func testOnAppearLoadsSavedMusicApp() async {
        // Given
        let preference = MockMusicAppPreferenceRepository(currentApp: .appleMusic)
        let store = TestStore(initialState: SettingsFeature.State()) {
            SettingsFeature(
                getMusicAccessTokenUseCase: MockGetMusicAccessTokenUseCase(token: nil),
                authorizeMusicUseCase: MockAuthorizeMusicUseCase(),
                disconnectMusicUseCase: MockDisconnectMusicUseCase(),
                fetchUserProfileUseCase: MockFetchUserProfileUseCase(profile: nil),
                musicAppPreferenceRepository: preference
            )
        }

        // When, Then
        await store.send(.onAppear) {
            $0.musicApp = .appleMusic
        }
        await store.receive(\.fetchProfileResponse.success)
    }

    @Test("음악 앱을 고르면 기기에 저장한다 (SET-002)")
    func testMusicAppSelectedSavesChoice() async {
        // Given
        let preference = MockMusicAppPreferenceRepository()
        let store = TestStore(initialState: SettingsFeature.State()) {
            SettingsFeature(
                getMusicAccessTokenUseCase: MockGetMusicAccessTokenUseCase(token: nil),
                authorizeMusicUseCase: MockAuthorizeMusicUseCase(),
                disconnectMusicUseCase: MockDisconnectMusicUseCase(),
                fetchUserProfileUseCase: MockFetchUserProfileUseCase(profile: nil),
                musicAppPreferenceRepository: preference
            )
        }

        // When, Then
        await store.send(.musicAppSelected(.appleMusic)) {
            $0.musicApp = .appleMusic
        }
        #expect(preference.savedApps == [.appleMusic])
    }
}
