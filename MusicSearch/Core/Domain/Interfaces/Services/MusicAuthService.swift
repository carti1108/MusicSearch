//
//  MusicAuthService.swift
//  MusicSearch
//
//  Created by Kiseok on 7/9/26.
//

import Foundation

public protocol MusicAuthService: Sendable {
    func getAccessToken() -> String?
    func getValidAccessToken() async throws -> String
    func authorize() async throws
    func disconnect()
}
