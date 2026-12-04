package com.musicsearch.back.domain.recommendation

import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertTrue

class TrackSelectorTests {

    private fun selector(randomize: Boolean = false, seed: Int = 42) =
        TrackSelector(RecommendationSettings(randomize = randomize), Random(seed))

    private fun scored(title: String, score: Double, artist: String = "Artist $title") =
        Scored(track(title, artist = artist), score)

    @Test
    fun `점수 0 이하 후보는 고르지 않는다`() =
        assertTrue(selector().select(listOf(scored("A", 0.0), scored("B", -0.1)), limit = 20).isEmpty())

    @Test
    fun `한 아티스트는 최대 2곡이다`() {
        val candidates = (1..5).map { scored("S$it", 1.0 - it * 0.01, artist = "Same") } + scored("Other", 0.5)
        val result = selector().select(candidates, limit = 20)
        assertEquals(3, result.size)
        assertEquals(2, result.count { it.artist == "Same" })
    }

    @Test
    fun `후보는 가수당 5곡까지만 모아 몇 가수가 상위를 차지해도 20곡을 채운다`() {
        // 가수 5명이 30곡씩 상위를 차지하고(상한이 없으면 후보 60곡이 2명뿐이라 4곡), 그 아래에 가수 20명이 1곡씩 있다
        val heavy = (1..5).flatMap { a -> (1..30).map { scored("H$a-$it", 2.0 - a * 0.01 - it * 0.0001, artist = "Heavy $a") } }
        val light = (1..20).map { scored("L$it", 1.0 - it * 0.001) }
        val settings = RecommendationSettings(randomize = false, candidatePoolSize = 60)

        val result = TrackSelector(settings, Random(0)).select(heavy + light, limit = 20)

        // 후보 45곡 = 가수 5명 × 5곡 + 가벼운 가수 20명. 결과는 무거운 가수 5명 × 2곡 + 가벼운 가수 10곡
        assertEquals(20, result.size)
        assertEquals(10, result.count { it.artist.startsWith("Artist L") })
    }

    @Test
    fun `후보가 모자라면 있는 만큼만 돌려준다`() =
        assertEquals(3, selector().select(listOf(scored("A", 0.9), scored("B", 0.8), scored("C", 0.7)), limit = 20).size)

    @Test
    fun `exclude에 든 곡은 빠진다`() {
        val a = scored("A", 0.9)
        val result = selector().select(listOf(a, scored("B", 0.8)), limit = 20, exclude = setOf(a.track.id))
        assertEquals(listOf("B"), result.map { it.title })
    }

    @Test
    fun `randomize false면 점수 내림차순 상위 limit곡이다`() {
        val candidates = listOf(scored("C", 0.3), scored("A", 0.9), scored("B", 0.6))
        assertEquals(listOf("A", "B"), selector().select(candidates, limit = 2).map { it.title })
    }

    @Test
    fun `randomize true면 상위 100곡 밖의 곡은 절대 뽑히지 않는다`() {
        val candidates = (1..150).map { scored("T$it", 1.0 - it * 0.001) }
        val outside = candidates.drop(100).map { it.track.id }.toSet()
        val selector = selector(randomize = true)
        repeat(1000) {
            val picked = selector.select(candidates, limit = 20).map { it.id }
            assertEquals(20, picked.size)
            assertTrue(picked.none { it in outside })
        }
    }

    @Test
    fun `randomize true여도 상위 후보 안에서 순서가 섞인다`() {
        val candidates = (1..100).map { scored("T$it", 1.0) }
        val first = selector(randomize = true, seed = 1).select(candidates, limit = 20).map { it.title }
        val second = selector(randomize = true, seed = 2).select(candidates, limit = 20).map { it.title }
        assertTrue(first != second)
    }

    @Test
    fun `점수가 아주 작아도 가중 무작위가 점수순으로 굳지 않는다`() {
        val candidates = (1..100).map { scored("T$it", 0.001) }
        val first = selector(randomize = true, seed = 1).select(candidates, limit = 20).map { it.title }
        val second = selector(randomize = true, seed = 2).select(candidates, limit = 20).map { it.title }
        assertTrue(first != second)
    }

    @Test
    fun `잘못된 설정값은 만들 때 거부한다`() {
        assertFailsWith<IllegalArgumentException> { RecommendationSettings(candidatePoolSize = 0) }
        assertFailsWith<IllegalArgumentException> { RecommendationSettings(maxPerArtist = 0) }
        assertFailsWith<IllegalArgumentException> { RecommendationSettings(relationWeightInSimilarity = 1.5) }
    }

    @Test
    fun `같은 시드의 Random이면 같은 결과다`() {
        val candidates = (1..120).map { scored("T$it", 1.0 - it * 0.005) }
        assertEquals(
            selector(randomize = true, seed = 7).select(candidates, limit = 20),
            selector(randomize = true, seed = 7).select(candidates, limit = 20),
        )
    }
}
