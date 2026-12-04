package com.musicsearch.back.infrastructure.table

import com.musicsearch.back.domain.recommendation.ArtistProfile
import com.musicsearch.back.domain.recommendation.ArtistProfileRegistry
import java.util.Locale

/** `seed-artists.json`: 가수 사전. 카탈로그 수집 대상이자 곡 기본 장르·연결망의 출처 (REC-001 3절, ADR-0012) */
data class SeedArtistsTable(val artists: List<Entry> = emptyList()) {

    data class Entry(
        val name: String,
        val aliases: List<String> = emptyList(),
        val store: String = "us",
        val genres: List<String> = emptyList(),
        val related: List<String> = emptyList(),
    )

    /**
     * 장르는 장르 분류 표의 매핑에 있어야 한다. 어기면 [IllegalStateException].
     * 나머지 검증(스토어, 중복, related)은 [ArtistProfileRegistry]가 한다.
     */
    fun toRegistry(taxonomy: GenreTaxonomyTable): ArtistProfileRegistry {
        val knownGenres = taxonomy.genreToCategory.keys.map(::normalize).toSet()
        val profiles = artists.map { it.toProfile() }

        val unknownGenres = profiles.flatMap { p -> (p.genres - knownGenres).map { "${p.name}: $it" } }
        check(unknownGenres.isEmpty()) { "가수 사전: 장르 분류 표에 없는 장르 $unknownGenres" }
        return ArtistProfileRegistry(profiles)
    }

    private fun Entry.toProfile() = ArtistProfile(
        name = name.trim(),
        aliases = aliases.map(String::trim).filter(String::isNotEmpty).toSet(),
        store = store.trim().lowercase(Locale.ROOT),
        genres = genres.map(::normalize).filter(String::isNotEmpty).toSet(),
        related = related.map(String::trim).filter(String::isNotEmpty).toSet(),
    )

    private fun normalize(value: String) = value.trim().lowercase(Locale.ROOT)
}
