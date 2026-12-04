package com.musicsearch.back.infrastructure.cache

import com.musicsearch.back.domain.curation.CrateAlbum
import com.musicsearch.back.domain.curation.GenreCrate
import com.musicsearch.back.domain.curation.SimilarTracks
import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import java.time.Duration
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

/** 디깅·크레이트 캐시 어댑터: 앱과 키를 함께 써서 저장하고 읽는다 */
class InMemoryCachesTests {

    private val track = Track(id = "isrc:A", title = "Song", artist = "Artist", mbid = null, imageUrl = "https://i/640.jpg")

    @Test
    fun `디깅 결과는 앱과 시드 키가 모두 같아야 Hit다`() {
        val cache = InMemorySimilarTracksCache()
        val result = SimilarTracks("Get Lucky", "Daft Punk", listOf(track))

        cache.put("get lucky|daft punk", MusicApp.SPOTIFY, result, Duration.ofMinutes(30))

        assertEquals(result, cache.get("get lucky|daft punk", MusicApp.SPOTIFY))
        assertNull(cache.get("get lucky|daft punk", MusicApp.APPLE_MUSIC))
        assertNull(cache.get("other|daft punk", MusicApp.SPOTIFY))
    }

    @Test
    fun `크레이트는 앱과 장르 id가 모두 같아야 Hit다`() {
        val cache = InMemoryGenreCrateCache()
        val crate = GenreCrate("french-house", "French House", listOf(CrateAlbum("1", "Album", "Artist")), listOf(track))

        cache.put("french-house", MusicApp.SPOTIFY, crate, Duration.ofMinutes(30))

        assertEquals(crate, cache.get("french-house", MusicApp.SPOTIFY))
        assertNull(cache.get("french-house", MusicApp.APPLE_MUSIC))
        assertNull(cache.get("house", MusicApp.SPOTIFY))
    }
}
