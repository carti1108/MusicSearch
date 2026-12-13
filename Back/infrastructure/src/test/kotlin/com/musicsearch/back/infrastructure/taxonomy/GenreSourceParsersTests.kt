package com.musicsearch.back.infrastructure.taxonomy

import com.musicsearch.back.infrastructure.taxonomy.WikidataGenreLink.Kind
import kotlin.test.Test
import kotlin.test.assertEquals

class GenreSourceParsersTests {

    @Test
    fun `MusicBrainz장르페이지가있을때_읽으면_장르와전체수를주는지`() {
        // given
        val body = """
            {"genre-count": 2230, "genre-offset": 0, "genres": [
              {"id": "a1", "name": "shoegaze", "disambiguation": ""},
              {"id": "b2", "name": "  Dream Pop ", "disambiguation": ""}
            ]}
        """.trimIndent()

        // when
        val page = GenreSourceParsers.musicBrainzPage(body)

        // then
        assertEquals(2230, page.total)
        assertEquals(listOf(MusicBrainzGenre("a1", "shoegaze"), MusicBrainzGenre("b2", "dream pop")), page.genres)
    }

    @Test
    fun `Wikidata쿼리결과가있을때_읽으면_종류별연결을주는지`() {
        // given
        val body = """
            {"head": {"vars": ["from", "to", "kind"]}, "results": {"bindings": [
              {"from": {"type": "literal", "value": "mr"}, "to": {"type": "literal", "value": "pr"}, "kind": {"type": "literal", "value": "parent"}},
              {"from": {"type": "literal", "value": "kr"}, "to": {"type": "literal", "value": "rock"}, "kind": {"type": "literal", "value": "influence"}},
              {"from": {"type": "literal", "value": "x"}, "to": {"type": "literal", "value": "y"}, "kind": {"type": "literal", "value": "other"}}
            ]}}
        """.trimIndent()

        // when
        val links = GenreSourceParsers.wikidataLinks(body)

        // then
        assertEquals(listOf(WikidataGenreLink("mr", "pr", Kind.PARENT), WikidataGenreLink("kr", "rock", Kind.INFLUENCE)), links)
    }
}
