package com.musicsearch.back.infrastructure.taxonomy

import kotlin.test.Test
import kotlin.test.assertEquals

class WikipediaLinkResolverTests {

    private val genres = listOf(
        MusicBrainzGenre("mb-dnb", "drum and bass"),
        MusicBrainzGenre("mb-dark", "darkstep"),
        MusicBrainzGenre("mb-fw", "footwork"),
        MusicBrainzGenre("mb-rumba", "rumba"),
        MusicBrainzGenre("mb-rhumba", "rhumba"),
    )

    private fun page(title: String, origins: List<String> = emptyList(), derivatives: List<String> = emptyList()) =
        WikipediaPage(title, WikipediaInfoboxLinks(origins = origins, subgenres = emptyList(), derivatives = derivatives, fusions = emptyList()))

    @Test
    fun `리다이렉트로이어진장르가있을때_잇으면_넘어간문서의정보상자를그장르것으로보지않는지`() {
        // given
        val snapshot = WikipediaSnapshot(
            titles = mapOf("Drum and bass" to listOf("mb-dnb"), "Darkstep" to listOf("mb-dark"), "Footwork (genre)" to listOf("mb-fw")),
            pages = listOf(page("Drum and bass", derivatives = listOf("Footwork (genre)"))),
        )

        // when
        val links = WikipediaLinkResolver.resolve(snapshot, genres)

        // then
        assertEquals(listOf(WikipediaGenreLinks("mb-dnb", derivatives = listOf("mb-fw"))), links)
    }

    @Test
    fun `링크대상이자기문서가있는장르일때_잇으면_리다이렉트대상보다그장르를고르는지`() {
        // given
        val snapshot = WikipediaSnapshot(
            titles = mapOf("Drum and bass" to listOf("mb-dnb"), "Darkstep" to listOf("mb-dark"), "Footwork (genre)" to listOf("mb-fw")),
            redirects = mapOf("Darkstep" to "Drum and bass", "Footwork" to "Footwork (genre)"),
            pages = listOf(page("Footwork (genre)", origins = listOf("Darkstep", "Footwork"))),
        )

        // when
        val links = WikipediaLinkResolver.resolve(snapshot, genres)

        // then
        assertEquals(listOf(WikipediaGenreLinks("mb-fw", origins = listOf("mb-dark"))), links)
    }

    @Test
    fun `여러장르가같은문서를쓸때_잇으면_이름이같은장르만고르는지`() {
        // given
        val snapshot = WikipediaSnapshot(
            titles = mapOf("Rumba" to listOf("mb-rhumba", "mb-rumba"), "Drum and bass" to listOf("mb-dnb")),
            pages = listOf(page("Rumba", origins = listOf("Drum and bass"))),
        )

        // when
        val links = WikipediaLinkResolver.resolve(snapshot, genres)

        // then
        assertEquals(listOf(WikipediaGenreLinks("mb-rumba", origins = listOf("mb-dnb"))), links)
    }
}
