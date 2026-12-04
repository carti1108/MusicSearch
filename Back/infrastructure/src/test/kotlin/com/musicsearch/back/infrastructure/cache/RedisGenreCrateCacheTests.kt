package com.musicsearch.back.infrastructure.cache

import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import com.musicsearch.back.domain.curation.CrateAlbum
import com.musicsearch.back.domain.curation.GenreCrate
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

class RedisGenreCrateCacheTests {

    private val ops = mockk<ValueOperations<String, String>>()
    private val redis = mockk<StringRedisTemplate> { every { opsForValue() } returns ops }
    private val cache = RedisGenreCrateCache(RedisJsonCache(redis, jacksonObjectMapper()))

    private val key = "crate:v1:spotify:french-house"
    private val crate = GenreCrate(
        genreId = "french-house",
        genreName = "French House",
        albums = listOf(CrateAlbum("617154241", "Random Access Memories", "Daft Punk", "https://i/640.jpg"), CrateAlbum("2", "Other", "Artist")),
        tracks = listOf(
            Track(
                id = "isrc:A", title = "Song", artist = "Artist", mbid = null, imageUrl = "https://i/640.jpg",
                link = TrackLink(MusicApp.SPOTIFY, "https://open.spotify.com/track/abc", TrackLink.Kind.TRACK),
            ),
        ),
    )

    @Test
    fun `저장한 크레이트를 앱과 장르 id 키로 읽는다`() {
        val json = slot<String>()
        every { ops.set(key, capture(json), Duration.ofMinutes(30)) } just Runs

        cache.put("french-house", MusicApp.SPOTIFY, crate, Duration.ofMinutes(30))
        every { ops.get(key) } returns json.captured

        assertEquals(crate, cache.get("french-house", MusicApp.SPOTIFY))
    }

    @Test
    fun `Redis 예외면 조회는 null이고 저장은 무시한다`() {
        every { ops.get(any()) } throws RedisConnectionFailureException("down")
        every { ops.set(any(), any(), any<Duration>()) } throws RedisConnectionFailureException("down")

        assertNull(cache.get("french-house", MusicApp.SPOTIFY))
        cache.put("french-house", MusicApp.SPOTIFY, crate, Duration.ofMinutes(30)) // 예외가 나오지 않는다
    }

    @Test
    fun `깨진 값이나 모르는 링크 종류는 Miss로 본다`() {
        every { ops.get(key) } returns "{not json"
        assertNull(cache.get("french-house", MusicApp.SPOTIFY))

        every { ops.get(key) } returns
            """{"genreId":"x","genreName":"X","albums":[],"tracks":[{"id":"a","title":"t","artist":"a","link":{"app":"SPOTIFY","url":"u","kind":"NOPE"}}]}"""
        assertNull(cache.get("french-house", MusicApp.SPOTIFY))
    }
}
