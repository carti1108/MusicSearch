package com.musicsearch.back.domain.catalog

import com.musicsearch.back.domain.recommendation.TrackKey

/**
 * 원본의 어떤 곡을 카탈로그로 옮길지 정하는 선택 기준 포트 (REC-001 3절, ADR-0011).
 * 기준을 넓힐 때(예: 판본이 많은 음반)는 구현체를 더한다.
 */
fun interface ImportSelection {
    /** @param artist 그 곡의 아티스트(트랙별 아티스트가 없으면 발매 아티스트) */
    fun accepts(artist: String, release: SourceRelease): Boolean
}

/** 시드 아티스트(`seed-artists.json`)의 곡만. 아티스트 이름은 정규화 키로 비교한다 */
class SeedArtistSelection(seedArtists: Collection<String>) : ImportSelection {
    private val seedKeys: Set<String> = seedArtists.map(TrackKey::ofArtist).toSet()

    override fun accepts(artist: String, release: SourceRelease): Boolean = TrackKey.ofArtist(artist) in seedKeys
}
