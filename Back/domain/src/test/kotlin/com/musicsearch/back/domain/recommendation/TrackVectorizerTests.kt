package com.musicsearch.back.domain.recommendation

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertTrue

class TrackVectorizerTests {

    private val taxonomy = object : GenreTaxonomy {
        private val table = mapOf("dream pop" to "indie", "shoegaze" to "indie", "hip hop" to "hiphop")
        override fun categoryOf(genre: String): String? = table[genre]
    }

    private val vectorizer = TrackVectorizer(taxonomy, RecommendationSettings())

    @Test
    fun `세부장르 칸 1과 대분류 칸 0점5를 함께 넣는다`() =
        assertEquals(mapOf("dream pop" to 1.0, "cat:indie" to 0.5), vectorizer.genreVector(setOf("Dream Pop")).weights)

    @Test
    fun `같은 대분류의 세부장르가 여럿이어도 대분류 칸은 0점5다`() =
        assertEquals(0.5, vectorizer.genreVector(setOf("dream pop", "shoegaze")).weights["cat:indie"])

    @Test
    fun `대분류가 같은 장르끼리는 부분 유사하다`() {
        val sim = vectorizer.genreVector(setOf("dream pop")).cosine(vectorizer.genreVector(setOf("shoegaze")))
        assertEquals(0.2, sim, 1e-9) // 0.25 / 1.25
    }

    @Test
    fun `대분류를 모르는 장르는 세부장르 칸만 갖는다`() =
        assertEquals(mapOf("vaporwave" to 1.0), vectorizer.genreVector(setOf("vaporwave")).weights)

    @Test
    fun `장르가 없으면 빈 벡터다`() {
        assertTrue(vectorizer.genreVector(emptySet()).isZero())
    }

    @Test
    fun `카탈로그 곡은 정규화 키를 갖고 이미지 없는 Track으로 바뀐다`() {
        val track = CatalogTrack(
            id = "isrc:USQX91300108", title = "Get Lucky (feat. Pharrell Williams)", artist = "Daft Punk",
            isrc = "USQX91300108", mbid = null, releaseDate = "2013-04-19", genres = setOf("disco"), popularity = 0.4,
        )
        assertEquals(TrackKey.of("Get Lucky", "Daft Punk"), track.key)
        assertEquals("daft punk", track.artistKey)
        val converted = track.toTrack()
        assertEquals("isrc:USQX91300108", converted.id)
        assertEquals("2013-04-19", converted.releaseDate)
        assertNull(converted.imageUrl)
    }
}
