//
//  PlaylistExportService.swift
//  MusicSearch
//
//  Created by Kiseok on 7/9/26.
//

import Foundation

public protocol PlaylistExportService: Sendable {
    func getUserProfile(token: String) async throws -> String
    /// 설정 화면에 보일 계정 닉네임(SET-001). 없으면 nil.
    func getDisplayName(token: String) async throws -> String?
    func createPlaylist(userId: String, name: String, token: String) async throws -> String
    func searchTrack(title: String, artist: String, token: String) async throws -> String?
    func addItemsToPlaylist(playlistId: String, uris: [String], token: String) async throws
}
