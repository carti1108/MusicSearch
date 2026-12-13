package com.musicsearch.back.domain.recommendation

import kotlin.math.ln
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertTrue

class GenreGraphTests {

    private val graph = GenreGraph(
        listOf(
            GenreNode("post-punk", "post-punk", "rock"),
            GenreNode("shoegaze", "shoegaze", "indie", parentIds = setOf("dream-pop"), relatedIds = setOf("noise-pop")),
            GenreNode("dream-pop", "dream pop", "pop"),
            GenreNode("noise-pop", "noise pop", "indie"),
            GenreNode("slowcore", "slowcore", "indie", parentIds = setOf("dream-pop")),
            GenreNode("k-ballad", "k-ballad", "ballad"),
            GenreNode("indie-rock", "indie rock", "indie"),
        ),
    )

    @Test
    fun `장르 이름은 소문자로 바꾸고 공백을 하이픈으로 바꾼 id가 된다`() {
        assertEquals("dream-pop", GenreId.of("  Dream   Pop "))
        assertEquals("alternative-r&b", GenreId.of("alternative r&b"))
    }

    @Test
    fun `노드는 id 순으로 정렬된다`() {
        assertEquals(graph.nodes.map { it.id }.sorted(), graph.nodes.map { it.id })
    }

    @Test
    fun `계보나 인접으로 직접 이어지면 1점이고 방향은 따지지 않는다`() {
        assertEquals(GenreGraph.DIRECT, graph.graphScore("shoegaze", "dream-pop"))
        assertEquals(GenreGraph.DIRECT, graph.graphScore("dream-pop", "shoegaze"))
        assertEquals(GenreGraph.DIRECT, graph.graphScore("noise-pop", "shoegaze"))
    }

    @Test
    fun `같은 부모를 공유하면 형제 점수다`() {
        // dream-pop은 하위 장르 2개, 사전 7개, 둘 다 부모 1개
        assertEquals(GenreGraph.SIBLING * (1 - ln(2.0) / ln(7.0)), graph.graphScore("shoegaze", "slowcore"), 1e-9)
    }

    private val sizedParents = GenreGraph(
        listOf(
            GenreNode("folk", "folk", "c1"),
            GenreNode("drill", "drill", "c2"),
            GenreNode("a", "a", "c3", parentIds = setOf("folk")),
            GenreNode("b", "b", "c4", parentIds = setOf("folk")),
            GenreNode("c", "c", "c5", parentIds = setOf("folk")),
            GenreNode("d", "d", "c5", parentIds = setOf("folk")),
            GenreNode("x", "x", "c6", parentIds = setOf("drill")),
            GenreNode("y", "y", "c7", parentIds = setOf("drill")),
        ),
    )

    @Test
    fun `하위장르가많은부모를공유할때_점수를구하면_하위장르가적은부모보다낮은지`() {
        // given / when
        val broad = sizedParents.graphScore("a", "b")
        val narrow = sizedParents.graphScore("x", "y")

        // then: 사전 8개, folk 하위 4개 → 1 − ln4/ln8 = 1/3, drill 하위 2개 → 1 − ln2/ln8 = 2/3
        assertEquals(0.2, broad, 1e-9)
        assertEquals(0.4, narrow, 1e-9)
    }

    @Test
    fun `부모공유점수가낮아도대분류가같을때_점수를구하면_대분류점수인지`() {
        // when / then
        assertEquals(GenreGraph.SAME_CATEGORY, sizedParents.graphScore("c", "d"))
    }

    @Test
    fun `부모가많은장르일때_점수를구하면_적은쪽부모수로나누는지`() {
        // given
        val graph = GenreGraph(
            listOf(
                GenreNode("p", "p", "c1"),
                GenreNode("q", "q", "c2"),
                GenreNode("many", "many", "c3", parentIds = setOf("p", "q")),
                GenreNode("one", "one", "c4", parentIds = setOf("p")),
            ),
        )

        // when
        val score = graph.graphScore("many", "one")

        // then: 사전 4개, p 하위 2개 → 1 − ln2/ln4 = 0.5, 적은 쪽 부모 1개
        assertEquals(0.3, score, 1e-9)
    }

    @Test
    fun `대분류만 같으면 대분류 점수고 아무 관계가 없으면 0이다`() {
        assertEquals(GenreGraph.SAME_CATEGORY, graph.graphScore("noise-pop", "indie-rock"))
        assertEquals(0.0, graph.graphScore("post-punk", "k-ballad"))
    }

    @Test
    fun `사전에 없는 parentIds가 있으면 실패한다`() {
        val e = assertFailsWith<IllegalStateException> {
            GenreGraph(listOf(GenreNode("shoegaze", "shoegaze", "indie", parentIds = setOf("ghost-genre"))))
        }
        assertTrue(e.message!!.contains("shoegaze → ghost-genre"))
    }

    @Test
    fun `사전에 없는 relatedIds가 있으면 실패한다`() {
        assertFailsWith<IllegalStateException> {
            GenreGraph(listOf(GenreNode("shoegaze", "shoegaze", "indie", relatedIds = setOf("ghost-genre"))))
        }
    }

    @Test
    fun `자기 자신을 가리키거나 id가 겹치면 실패한다`() {
        assertFailsWith<IllegalStateException> {
            GenreGraph(listOf(GenreNode("shoegaze", "shoegaze", "indie", parentIds = setOf("shoegaze"))))
        }
        assertFailsWith<IllegalStateException> {
            GenreGraph(listOf(GenreNode("pop", "pop", "pop"), GenreNode("pop", "Pop", "pop")))
        }
    }

    @Test
    fun `상위장르가순환할때_그래프를만들면_실패하는지`() {
        // given
        val nodes = listOf(
            GenreNode("a", "a", "rock", parentIds = setOf("b")),
            GenreNode("b", "b", "rock", parentIds = setOf("c")),
            GenreNode("c", "c", "rock", parentIds = setOf("a")),
        )

        // when / then
        assertFailsWith<IllegalStateException> { GenreGraph(nodes) }
    }
}
