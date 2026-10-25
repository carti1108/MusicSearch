//
//  ArchiveDesignMappingTests.swift
//  MusicSearchTests
//

import Foundation
import Testing
import MSDesignSystem
import ArchiveDomain
import ArchiveSharedTesting
import ArchiveSharedPresentation

@Suite struct ArchiveDesignMappingTests {
	@Test func singleGenre() {
		#expect(ArchiveDesignMapping.meta(for: .stub(genres: ["R&B"], rating: 3)) == DSTrackRowMeta(genre: "R&B", rating: 3))
	}

	@Test func multipleGenresShowCount() {
		#expect(ArchiveDesignMapping.meta(for: .stub(genres: ["R&B", "Soul", "Pop"], rating: 4.5)).genre == "R&B +2")
	}

	@Test func noGenreFallsBack() {
		#expect(ArchiveDesignMapping.meta(for: .stub(genres: [], rating: 3)).genre == "기타")
	}

	@Test func coverDataBecomesArtwork() {
		let data = Data([0x01])
		#expect(ArchiveDesignMapping.artwork(for: .stub(coverImageData: data)) == .data(data))
		#expect(ArchiveDesignMapping.artwork(for: .stub(coverImageData: nil)) == .data(nil))
	}
}
