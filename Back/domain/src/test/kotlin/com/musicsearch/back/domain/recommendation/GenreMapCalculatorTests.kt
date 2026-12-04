package com.musicsearch.back.domain.recommendation

import kotlin.math.hypot
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertTrue

class GenreMapCalculatorTests {

    private val graph = GenreGraph(
        listOf(
            GenreNode("dream-pop", "dream pop", "pop"),
            GenreNode("shoegaze", "shoegaze", "indie", parentIds = setOf("dream-pop")),
            GenreNode("slowcore", "slowcore", "indie", parentIds = setOf("dream-pop")),
            GenreNode("indie-pop", "indie pop", "pop", relatedIds = setOf("dream-pop")),
            GenreNode("k-ballad", "k-ballad", "ballad"),
            GenreNode("k-pop", "k-pop", "kpop"),
            GenreNode("post-punk", "post-punk", "rock"),
        ),
    )

    private val profiles = listOf(
        ArtistProfile("Slowdive", genres = setOf("shoegaze", "dream pop")),
        ArtistProfile("Beach House", genres = setOf("dream pop"), related = setOf("Slowdive")),
        ArtistProfile("Alvvays", genres = setOf("indie pop", "dream pop")),
        ArtistProfile("성시경", genres = setOf("k-ballad")),
        ArtistProfile("아이유", genres = setOf("k-pop", "k-ballad"), related = setOf("성시경")),
        ArtistProfile("Joy Division", genres = setOf("post-punk")),
    )

    private val calculator = GenreMapCalculator()

    private fun GenreMap.distance(a: String, b: String): Double {
        val left = nodes.first { it.id == a }
        val right = nodes.first { it.id == b }
        return hypot(left.x - right.x, left.y - right.y)
    }

    @Test
    fun `가수가 한 명 이상 있는 세부장르만 지도에 오른다`() {
        val map = calculator.calculate(graph, ArtistProfileRegistry(profiles))

        assertEquals(listOf("dream-pop", "indie-pop", "k-ballad", "k-pop", "post-punk", "shoegaze"), map.nodes.map { it.id })
    }

    @Test
    fun `계보와 공출현으로 이어진 쌍이 관계없는 쌍보다 가깝다`() {
        val map = calculator.calculate(graph, ArtistProfileRegistry(profiles))

        assertTrue(map.distance("shoegaze", "dream-pop") < map.distance("shoegaze", "k-ballad"))
        assertTrue(map.distance("k-pop", "k-ballad") < map.distance("k-pop", "dream-pop"))
        assertTrue(map.distance("indie-pop", "dream-pop") < map.distance("indie-pop", "post-punk"))
    }

    @Test
    fun `같은 입력이면 좌표가 완전히 같고 가수 순서에도 흔들리지 않는다`() {
        val first = calculator.calculate(graph, ArtistProfileRegistry(profiles))
        val second = calculator.calculate(graph, ArtistProfileRegistry(profiles))
        val reversed = calculator.calculate(graph, ArtistProfileRegistry(profiles.reversed()))

        assertEquals(first, second)
        assertEquals(first, reversed)
    }

    @Test
    fun `좌표는 -1에서 1 사이로 정규화된다`() {
        val map = calculator.calculate(graph, ArtistProfileRegistry(profiles))

        assertTrue(map.nodes.all { it.x in -1.0..1.0 && it.y in -1.0..1.0 })
        assertEquals(1.0, map.nodes.maxOf { maxOf(kotlin.math.abs(it.x), kotlin.math.abs(it.y)) }, 1e-9)
    }

    @Test
    fun `인접 목록은 유사도 순이고 0점 장르와 자기 자신은 빠진다`() {
        val map = calculator.calculate(graph, ArtistProfileRegistry(profiles))
        val shoegaze = map.nodes.first { it.id == "shoegaze" }
        val postPunk = map.nodes.first { it.id == "post-punk" }

        assertEquals("dream-pop", shoegaze.neighborIds.first())
        assertTrue("shoegaze" !in shoegaze.neighborIds)
        assertEquals(emptyList(), postPunk.neighborIds)
    }

    @Test
    fun `계보 목록은 지도에 오른 장르만 남긴다`() {
        val map = calculator.calculate(graph, ArtistProfileRegistry(profiles))

        assertEquals(listOf("dream-pop"), map.nodes.first { it.id == "shoegaze" }.parentIds)
    }

    @Test
    fun `가수가 없으면 빈 지도고 하나뿐이면 원점이다`() {
        assertTrue(calculator.calculate(graph, ArtistProfileRegistry(emptyList())).isEmpty)

        val single = calculator.calculate(graph, ArtistProfileRegistry(listOf(ArtistProfile("Joy Division", genres = setOf("post-punk")))))
        assertEquals(0.0, single.nodes.single().x)
        assertEquals(0.0, single.nodes.single().y)
    }

    @Test
    fun `가수 장르가 그래프에 없으면 실패한다`() {
        assertFailsWith<IllegalStateException> {
            calculator.calculate(graph, ArtistProfileRegistry(listOf(ArtistProfile("X", genres = setOf("vaporwave")))))
        }
    }
}
