package com.musicsearch.back.domain.recommendation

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
        assertEquals(GenreGraph.SIBLING, graph.graphScore("shoegaze", "slowcore"))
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
