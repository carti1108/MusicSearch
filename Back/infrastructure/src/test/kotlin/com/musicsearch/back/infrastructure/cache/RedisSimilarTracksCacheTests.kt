package com.musicsearch.back.infrastructure.cache

import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import com.musicsearch.back.domain.curation.SimilarTracks
import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackLink
import io.mockk.Runs
import io.mockk.every
import io.mockk.just
import io.mockk.mockk
import io.mockk.slot
import org.springframework.data.redis.RedisConnectionFailureException
import org.springframework.data.redis.core.StringRedisTemplate
import org.springframework.data.redis.core.ValueOperations
import java.time.Duration
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class RedisSimilarTracksCacheTests {

    private val ops = mockk<ValueOperations<String, String>>()
    private val redis = mockk<StringRedisTemplate> { every { opsForValue() } returns ops }
    private val cache = RedisSimilarTracksCache(RedisJsonCache(redis, jacksonObjectMapper()))

    private val seedKey = "get lucky|daft punk"
    private val key = "curation:similar:v2:spotify:get lucky|daft punk"
    private val result = SimilarTracks(
        seedTitle = "Get Lucky",
        seedArtist = "Daft Punk",
        tracks = listOf(
            Track(
                id = "isrc:A", title = "Song", artist = "Artist", mbid = null, imageUrl = "https://i/640.jpg",
                thumbnailUrl = "https://i/64.jpg", albumTitle = "Album", albumType = "single", releaseDate = "2021-05",
                link = TrackLink(MusicApp.SPOTIFY, "https://open.spotify.com/track/abc", TrackLink.Kind.TRACK),
            ),
            Track(id = "key:other|artist", title = "Other", artist = "Artist", mbid = null, imageUrl = null),
        ),
    )

    @Test
    fun `저장한 결과를 같은 키로 읽는다`() {
        val json = slot<String>()
        every { ops.set(key, capture(json), Duration.ofMinutes(30)) } just Runs

        cache.put(seedKey, MusicApp.SPOTIFY, result, Duration.ofMinutes(30))
        every { ops.get(key) } returns json.captured

        assertEquals(result, cache.get(seedKey, MusicApp.SPOTIFY))
    }

    @Test
    fun `Redis 예외면 조회는 null이고 저장은 무시한다`() {
        every { ops.get(any()) } throws RedisConnectionFailureException("down")
        every { ops.set(any(), any(), any<Duration>()) } throws RedisConnectionFailureException("down")

        assertNull(cache.get(seedKey, MusicApp.SPOTIFY))
        cache.put(seedKey, MusicApp.SPOTIFY, result, Duration.ofMinutes(30)) // 예외가 나오지 않는다
    }

    @Test
    fun `깨진 값은 Miss로 본다`() {
        every { ops.get(key) } returns "{not json"

        assertNull(cache.get(seedKey, MusicApp.SPOTIFY))
    }
}
