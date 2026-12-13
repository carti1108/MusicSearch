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
        ArtistProfile("Low", genres = setOf("slowcore", "dream pop")),
    )

    private val calculator = GenreMapCalculator()

    private fun GenreMap.distance(a: String, b: String): Double {
        val left = nodes.first { it.id == a }
        val right = nodes.first { it.id == b }
        return hypot(left.x - right.x, left.y - right.y)
    }

    @Test
    fun `가수가없는장르가있을때_지도를계산하면_사전의모든세부장르가오르는지`() {
        // given: slowcore를 쓰는 가수 Low를 뺀다
        val withoutSlowcore = ArtistProfileRegistry(profiles.filterNot { it.name == "Low" })

        // when
        val map = calculator.calculate(graph, withoutSlowcore)

        // then
        assertEquals(listOf("dream-pop", "indie-pop", "k-ballad", "k-pop", "post-punk", "shoegaze", "slowcore"), map.nodes.map { it.id })
    }

    @Test
    fun `가수가없는장르일때_지도를계산하면_그래프점수로인접장르를정하는지`() {
        // given: slowcore를 쓰는 가수 Low를 뺀다
        val withoutSlowcore = ArtistProfileRegistry(profiles.filterNot { it.name == "Low" })

        // when
        val map = calculator.calculate(graph, withoutSlowcore)

        // then: slowcore는 dream-pop과 직접 이어진다
        assertEquals("dream-pop", map.nodes.first { it.id == "slowcore" }.neighborIds.first())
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
    fun `장르가 없으면 빈 지도고 하나뿐이면 원점이다`() {
        assertTrue(calculator.calculate(GenreGraph(emptyList()), ArtistProfileRegistry(emptyList())).isEmpty)

        val single = calculator.calculate(GenreGraph(listOf(GenreNode("post-punk", "post-punk", "rock"))), ArtistProfileRegistry(emptyList()))
        assertEquals(0.0, single.nodes.single().x)
        assertEquals(0.0, single.nodes.single().y)
    }

    @Test
    fun `미리계산한좌표를받았을때_지도를계산하면_그좌표를쓰는지`() {
        // given
        val artists = ArtistProfileRegistry(profiles)
        val layout = GenreLayout(graph.nodes.associate { it.id to (0.5 to -0.5) })

        // when
        val map = calculator.calculate(graph, artists, layout)

        // then
        assertTrue(map.nodes.all { it.x == 0.5 && it.y == -0.5 })
        assertEquals("dream-pop", map.nodes.first { it.id == "shoegaze" }.neighborIds.first())
    }

    @Test
    fun `좌표의장르목록이사전과다를때_지도를계산하면_실패하는지`() {
        // given
        val layout = GenreLayout(mapOf("shoegaze" to (0.0 to 0.0)))

        // when / then
        assertFailsWith<IllegalStateException> { calculator.calculate(graph, ArtistProfileRegistry(profiles), layout) }
    }

    @Test
    fun `좌표를계산하면_사전의모든세부장르좌표를정규화해주는지`() {
        // when
        val layout = calculator.layout(graph, ArtistProfileRegistry(profiles))

        // then
        assertEquals(graph.nodes.map { it.id }.toSet(), layout.coordinates.keys)
        assertEquals(1.0, layout.coordinates.values.maxOf { maxOf(kotlin.math.abs(it.first), kotlin.math.abs(it.second)) }, 1e-9)
    }

    @Test
    fun `가수 장르가 그래프에 없으면 실패한다`() {
        assertFailsWith<IllegalStateException> {
            calculator.calculate(graph, ArtistProfileRegistry(listOf(ArtistProfile("X", genres = setOf("vaporwave")))))
        }
    }
}
