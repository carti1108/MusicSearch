package com.musicsearch.back.domain.recommendation

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNotNull
import kotlin.test.assertNull
import kotlin.test.assertTrue

class CatalogSnapshotTests {

    private val vectorizer = TrackVectorizer(
        FakeGenreTaxonomy(mapOf("disco" to "dance")),
        FakeGenreMoodTable(categories = mapOf("dance" to mapOf("energetic" to 1.0))),
        RecommendationSettings(),
    )

    private fun snapshotOf(vararg tracks: CatalogTrack) = CatalogSnapshot(tracks.toList(), vectorizer)

    @Test
    fun `비어 있는 스냅샷이면 current는 TRACKS 소스 실패를 던진다`() {
        val e = assertFailsWith<SourceUnavailableException> { CatalogSnapshotHolder(snapshotOf()).current() }
        assertEquals(SourceKind.TRACKS, e.kind)
    }

    @Test
    fun `교체 전에 꺼낸 스냅샷은 교체 후에도 그대로다`() {
        val holder = CatalogSnapshotHolder(snapshotOf(track("A")))
        val before = holder.current()
        holder.replace(snapshotOf(track("B")))
        assertEquals(listOf("A"), before.entries.map { it.track.title })
        assertEquals(listOf("B"), holder.current().entries.map { it.track.title })
    }

    @Test
    fun `정규화 키와 아티스트 키로 찾는다`() {
        val s = snapshotOf(track("Get Lucky", artist = "Daft Punk"), track("One More Time", artist = "Daft Punk"))
        assertNotNull(s.findByKey(TrackKey.of("get lucky (feat. x)", "DAFT PUNK")))
        assertNull(s.findByKey(TrackKey.of("Around the World", "Daft Punk")))
        assertEquals(2, s.findByArtistKey(TrackKey.ofArtist("daft punk")).size)
        assertTrue(s.findByArtistKey("nobody").isEmpty())
    }

    @Test
    fun `생성 시 곡마다 장르 벡터와 무드 벡터를 계산해 둔다`() {
        val entry = snapshotOf(track("A", genres = setOf("disco"))).entries.single()
        assertEquals(mapOf("disco" to 1.0, "cat:dance" to 0.5), entry.genreVector.weights)
        assertEquals(mapOf("energetic" to 1.0), entry.moodVector.weights)
    }
}
