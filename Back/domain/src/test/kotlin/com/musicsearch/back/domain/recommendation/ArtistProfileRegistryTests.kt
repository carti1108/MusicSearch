package com.musicsearch.back.domain.recommendation

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull

class ArtistProfileRegistryTests {

    private val registry = ArtistProfileRegistry(
        listOf(
            ArtistProfile("Mk.gee", related = setOf("Dijon", "The Blue Nile")),
            ArtistProfile("Dijon", related = setOf("Bon Iver")),
            ArtistProfile("The Blue Nile"),
            ArtistProfile("Bon Iver"),
            ArtistProfile("Blood Orange", related = setOf("The Blue Nile")),
            ArtistProfile("검정치마", aliases = setOf("The Black Skirts"), related = setOf("Mk.gee")),
            ArtistProfile("Lone"),
        ),
    )

    @Test
    fun `이름과 별칭을 정규화 키로 찾는다`() {
        assertEquals("검정치마", registry.findByArtist("the black skirts")?.name)
        assertEquals("Mk.gee", registry.findByArtist("MK GEE")?.name)
        assertNull(registry.findByArtist("Nobody"))
    }

    @Test
    fun `직접 연결은 1점이고 한쪽만 적어도 양쪽으로 본다`() {
        val scores = registry.relationScores("The Blue Nile")

        assertEquals(1.0, scores[TrackKey.ofArtist("Mk.gee")])
        assertEquals(1.0, scores[TrackKey.ofArtist("Blood Orange")])
    }

    @Test
    fun `같은 가수 0점5, 서로의 related에 같은 가수가 있으면 0점4, 나머지는 없다`() {
        val scores = registry.relationScores("Blood Orange")

        assertEquals(0.5, scores[TrackKey.ofArtist("Blood Orange")])
        assertEquals(0.4, scores[TrackKey.ofArtist("Mk.gee")]) // 둘 다 The Blue Nile을 적음
        assertNull(scores[TrackKey.ofArtist("Lone")])
        assertNull(scores[TrackKey.ofArtist("Bon Iver")])
    }

    @Test
    fun `점수는 별칭 키로도 조회된다`() {
        val scores = registry.relationScores("Mk.gee")

        assertEquals(1.0, scores[TrackKey.ofArtist("검정치마")])
        assertEquals(1.0, scores[TrackKey.ofArtist("The Black Skirts")])
    }

    @Test
    fun `직접 연결 가수는 한쪽만 적어도 양쪽에서 보인다`() {
        val blueNile = registry.findByArtist("The Blue Nile")!!

        assertEquals(setOf("Mk.gee", "Blood Orange"), registry.linkedOf(blueNile).map { it.name }.toSet())
    }

    @Test
    fun `사전에 없는 시드는 빈 점수다`() {
        assertEquals(emptyMap(), registry.relationScores("Nobody"))
    }

    @Test
    fun `스토어가 us jp가 아니면 실패한다`() {
        assertFailsWith<IllegalStateException> { ArtistProfileRegistry(listOf(ArtistProfile("A", store = "kr"))) }
    }

    @Test
    fun `이름이나 별칭이 겹치면 실패한다`() {
        assertFailsWith<IllegalStateException> {
            ArtistProfileRegistry(listOf(ArtistProfile("Air"), ArtistProfile("AIR (French band)", aliases = setOf("air"))))
        }
    }

    @Test
    fun `related에 사전에 없는 가수가 있으면 실패한다`() {
        val e = assertFailsWith<IllegalStateException> {
            ArtistProfileRegistry(listOf(ArtistProfile("A", related = setOf("Ghost"))))
        }
        assertEquals(true, e.message?.contains("A → Ghost"))
    }
}
