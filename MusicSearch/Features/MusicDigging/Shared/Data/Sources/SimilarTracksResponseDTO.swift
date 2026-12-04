//
//  SimilarTracksResponseDTO.swift
//  MusicSearch
//

import Foundation
import MSDomain
import MSInfrastructure

struct SimilarTracksResponseDTO: Decodable {
	let tracks: [CuratedTrackDTO]

	func toDomain() -> [Track] {
		self.tracks.map { $0.toDomain() }
	}
}
