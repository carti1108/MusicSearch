package com.musicsearch.back.infrastructure.cache

import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import com.musicsearch.back.domain.curation.GridCoordinate
import com.musicsearch.back.domain.curation.WeatherCuration
import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackLink
import com.musicsearch.back.domain.weather.Weather
import com.musicsearch.back.domain.weather.WeatherCondition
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
import kotlin.test.assertTrue

class RedisCurationCacheTests {

    private val ops = mockk<ValueOperations<String, String>>()
    private val redis = mockk<StringRedisTemplate> { every { opsForValue() } returns ops }
    private val cache = RedisCurationCache(RedisJsonCache(redis, jacksonObjectMapper()))

    private val coordinate = GridCoordinate.of(37.5665, 126.978)
    private val key = "curation:weather:v3:spotify:37.57:126.98"
    private val curation = WeatherCuration(
        Weather(WeatherCondition.RAIN, 12.3, "Seoul", "light rain", "10d"),
        listOf(
            Track(
                id = "id-1", title = "Song", artist = "Artist", mbid = "mbid-1", imageUrl = "https://i/640.jpg",
                thumbnailUrl = "https://i/64.jpg", albumTitle = "Album", albumType = "single", releaseDate = "2021-05",
                link = TrackLink(MusicApp.SPOTIFY, "https://open.spotify.com/track/abc", TrackLink.Kind.TRACK),
            ),
            Track(id = "id-2", title = "Other", artist = "Artist", mbid = null, imageUrl = null),
        ),
    )

    @Test
    fun `v3 키(앱 포함)로 JSON과 TTL을 저장하고 다시 읽으면 같은 값이 된다`() {
        val json = slot<String>()
        every { ops.set(key, capture(json), Duration.ofMinutes(30)) } just Runs

        cache.put(coordinate, MusicApp.SPOTIFY, curation, Duration.ofMinutes(30))
        every { ops.get(key) } returns json.captured

        assertEquals(curation, cache.get(coordinate, MusicApp.SPOTIFY))
        assertTrue(json.captured.contains("\"condition\":\"RAIN\""), "날씨 상태는 enum 이름으로 저장한다")
    }

    @Test
    fun `값이 없으면 null을 돌려준다`() {
        every { ops.get(key) } returns null

        assertNull(cache.get(coordinate, MusicApp.SPOTIFY))
    }

    @Test
    fun `Redis 조회가 실패하면 예외 대신 Miss로 처리한다`() {
        every { ops.get(any()) } throws RedisConnectionFailureException("down")

        assertNull(cache.get(coordinate, MusicApp.SPOTIFY))
    }

    @Test
    fun `Redis 저장이 실패해도 예외를 던지지 않는다`() {
        every { ops.set(any(), any(), any<Duration>()) } throws RedisConnectionFailureException("down")

        cache.put(coordinate, MusicApp.SPOTIFY, curation, Duration.ofMinutes(30)) // 예외가 나면 테스트 실패
    }

    @Test
    fun `형식이 맞지 않는 값은 Miss로 처리한다`() {
        val unknownCondition = """{"weather":{"condition":"TORNADO","temperature":1.0,"cityName":"X","description":"","iconCode":""},"tracks":[]}"""

        every { ops.get(key) } returns "{broken"
        assertNull(cache.get(coordinate, MusicApp.SPOTIFY))

        every { ops.get(key) } returns unknownCondition
        assertNull(cache.get(coordinate, MusicApp.SPOTIFY))

        val unknownApp = """{"weather":{"condition":"RAIN","temperature":1.0,"cityName":"X","description":"","iconCode":""},""" +
            """"tracks":[{"id":"1","title":"t","artist":"a","link":{"app":"MELON","url":"u","kind":"TRACK"}}]}"""
        every { ops.get(key) } returns unknownApp
        assertNull(cache.get(coordinate, MusicApp.SPOTIFY))
    }
}
