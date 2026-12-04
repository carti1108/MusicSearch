//
//  SimilarTracksError.swift
//  MusicSearch
//

import Foundation

public enum SimilarTracksError: Error, Equatable {
	case configurationError
	case networkError(String)
	case server(code: String, message: String)
}
