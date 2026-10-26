package com.musicsearch.back.domain.catalog

import com.musicsearch.back.domain.recommendation.TrackKey

/**
 * 원본의 어떤 곡을 카탈로그로 옮길지 정하는 선택 기준 포트 (REC-001 3절, ADR-0011).
 * 기준을 넓힐 때(예: 판본이 많은 음반)는 구현체를 더한다.
 */
fun interface ImportSelection {
    /** @param artist 그 곡의 아티스트(트랙별 아티스트가 없으면 발매 아티스트) */
    fun accepts(artist: SourceArtist, release: SourceRelease): Boolean
}

/** 두 기준을 모두 만족해야 옮긴다 */
fun ImportSelection.and(other: ImportSelection): ImportSelection =
    ImportSelection { artist, release -> accepts(artist, release) && other.accepts(artist, release) }

/** 공식 발매만 (부틀렉 등 비공식 발매 제외, REC-001 3절) */
object OfficialReleaseSelection : ImportSelection {
    override fun accepts(artist: SourceArtist, release: SourceRelease): Boolean = release.official
}

/**
 * 시드 아티스트(`seed-artists.json`)의 곡만 (REC-001 3절). 이름은 정규화 키로 비교한다.
 *
 * 동명이인: 시드 `Phoenix`는 구분 값이 없는 아티스트만 잡는다. 구분 값이 붙은 아티스트가 원하는 쪽이면
 * 시드에 `Dave (69)`처럼 구분 값까지 적는다.
 */
class SeedArtistSelection(seedArtists: Collection<String>) : ImportSelection {
    private val seeds: Set<Pair<String, String?>> = seedArtists.map(::parse).toSet()

    override fun accepts(artist: SourceArtist, release: SourceRelease): Boolean =
        (TrackKey.ofArtist(artist.name) to artist.variant) in seeds

    private fun parse(seed: String): Pair<String, String?> {
        val match = VARIANT.find(seed.trim())
        return if (match == null) TrackKey.ofArtist(seed) to null else TrackKey.ofArtist(match.groupValues[1]) to match.groupValues[2]
    }

    private companion object {
        val VARIANT = Regex("""^(.*?)\s+\((\d+)\)$""")
    }
}
