//
//  FetchTrackDeepLinkUseCase.swift
//  MusicSearch
//
//  Created by Kiseok on 7/9/26.
//

import Foundation

public protocol FetchTrackDeepLinkUseCase: Sendable {
    func execute(track: Track) async -> URL?
}

public final class FetchTrackDeepLinkUseCaseImpl: FetchTrackDeepLinkUseCase {
    private let musicAppService: MusicAppService

    public init(musicAppService: MusicAppService) {
        self.musicAppService = musicAppService
    }

    public func execute(track: Track) async -> URL? {
        // SET-002: 서버 추천 곡은 고른 앱 기준 링크(곡 또는 검색)를 받는다
        if let link = track.link {
            return link.url
        }
        if let spotifyUrl = track.spotifyUrl {
            return spotifyUrl
        }
        return await self.musicAppService.fetchDeepLink(for: track)
    }
}
