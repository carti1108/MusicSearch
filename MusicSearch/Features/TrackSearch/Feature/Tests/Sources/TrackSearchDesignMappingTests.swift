//
//  TrackSearchDesignMappingTests.swift
//  MusicSearchTests
//

import Testing
import MSDesignSystem
@testable import FeatureTrackSearch

@Suite struct TrackSearchDesignMappingTests {
	@Test func playingWinsOverSaved() {
		#expect(TrackSearchDesignMapping.state(isPreviewing: true, isArchived: true) == .playing)
	}

	@Test func savedWhenNotPlaying() {
		#expect(TrackSearchDesignMapping.state(isPreviewing: false, isArchived: true) == .saved)
	}

	@Test func defaultOtherwise() {
		#expect(TrackSearchDesignMapping.state(isPreviewing: false, isArchived: false) == .default)
	}
}
