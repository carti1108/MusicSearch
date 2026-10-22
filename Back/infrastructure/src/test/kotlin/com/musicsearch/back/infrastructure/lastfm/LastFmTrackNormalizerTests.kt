package com.musicsearch.back.infrastructure.lastfm

import com.musicsearch.back.infrastructure.lastfm.LastFmTopTracksResponse.Artist
import com.musicsearch.back.infrastructure.lastfm.LastFmTopTracksResponse.Image
import com.musicsearch.back.infrastructure.lastfm.LastFmTopTracksResponse.TrackItem
import java.util.UUID
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotEquals
import kotlin.test.assertNull

class LastFmTrackNormalizerTests {

    private fun item(
        title: String?,
        artist: String?,
        mbid: String? = null,
        images: List<Image> = emptyList(),
    ) = TrackItem(name = title, artist = Artist(artist), mbid = mbid, image = images)

    @Test
    fun `mbid가 있으면 id로 mbid를 쓴다`() {
        val track = LastFmTrackNormalizer.normalize(listOf(item("Song", "Artist", mbid = " mbid-1 "))).single()

        assertEquals("mbid-1", track.id)
        assertEquals("mbid-1", track.mbid)
    }

    @Test
    fun `mbid가 없으면 같은 곡은 요청마다 같은 id가 된다`() {
        val first = LastFmTrackNormalizer.normalize(listOf(item("Song", "Artist", mbid = ""))).single()
        val second = LastFmTrackNormalizer.normalize(listOf(item("Song", "Artist", mbid = null))).single()

        assertEquals(first.id, second.id)
        assertNull(first.mbid)
        UUID.fromString(first.id) // UUID 형식이어야 한다
    }

    @Test
    fun `id는 대소문자와 앞뒤 공백에 영향받지 않고, 다른 곡은 다른 id가 된다`() {
        val base = LastFmTrackNormalizer.normalize(listOf(item("Song", "Artist"))).single()
        val variant = LastFmTrackNormalizer.normalize(listOf(item("  SONG ", "artist  "))).single()
        val other = LastFmTrackNormalizer.normalize(listOf(item("Other Song", "Artist"))).single()

        assertEquals(base.id, variant.id)
        assertNotEquals(base.id, other.id)
    }

    @Test
    fun `제목이나 가수가 비어 있는 곡은 제외한다`() {
        val tracks = LastFmTrackNormalizer.normalize(
            listOf(item("", "Artist"), item("Song", "  "), item(null, "Artist"), item("Song", null), item("Valid", "Artist")),
        )

        assertEquals(listOf("Valid"), tracks.map { it.title })
    }

    @Test
    fun `같은 가수와 제목은 첫 번째만 남기고 순서를 지킨다`() {
        val tracks = LastFmTrackNormalizer.normalize(
            listOf(
                item("A", "X", mbid = "first"),
                item("B", "Y"),
                item("a", "x", mbid = "duplicate"),
                item("C", "Z"),
            ),
        )

        assertEquals(listOf("A", "B", "C"), tracks.map { it.title })
        assertEquals("first", tracks.first().id)
    }

    @Test
    fun `이미지는 extralarge를 우선하고 http를 https로 바꾼다`() {
        val track = LastFmTrackNormalizer.normalize(
            listOf(
                item(
                    "Song", "Artist",
                    images = listOf(Image("http://img/small.png", "small"), Image("http://img/xl.png", "extralarge")),
                ),
            ),
        ).single()

        assertEquals("https://img/xl.png", track.imageUrl)
    }

    @Test
    fun `extralarge가 없으면 비어있지 않은 첫 이미지를 쓴다`() {
        val track = LastFmTrackNormalizer.normalize(
            listOf(item("Song", "Artist", images = listOf(Image("", "small"), Image("https://img/m.png", "medium")))),
        ).single()

        assertEquals("https://img/m.png", track.imageUrl)
    }

    @Test
    fun `더미 별 이미지나 빈 이미지는 null이 된다`() {
        val dummy = "https://lastfm.freetls.fastly.net/i/u/300x300/2a96cbd8b46e442fc41c2b86b821562f.png"
        val tracks = LastFmTrackNormalizer.normalize(
            listOf(
                item("A", "X", images = listOf(Image(dummy, "extralarge"))),
                item("B", "Y", images = listOf(Image("", "extralarge"))),
                item("C", "Z"),
            ),
        )

        tracks.forEach { assertNull(it.imageUrl, "${it.title}의 이미지는 null이어야 한다") }
    }
}
