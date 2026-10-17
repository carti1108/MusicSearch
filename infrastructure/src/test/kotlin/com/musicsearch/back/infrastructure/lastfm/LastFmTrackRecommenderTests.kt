package com.musicsearch.back.infrastructure.lastfm

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.weather.Weather
import com.musicsearch.back.domain.weather.WeatherCondition
import com.musicsearch.back.infrastructure.config.LastFmProperties
import org.hamcrest.Matchers.startsWith
import org.springframework.http.HttpMethod
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.test.web.client.MockRestServiceServer
import org.springframework.test.web.client.RequestMatcher
import org.springframework.test.web.client.match.MockRestRequestMatchers.method
import org.springframework.test.web.client.match.MockRestRequestMatchers.queryParam
import org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo
import org.springframework.test.web.client.response.MockRestResponseCreators.withStatus
import org.springframework.test.web.client.response.MockRestResponseCreators.withSuccess
import org.springframework.web.client.RestClient
import kotlin.random.Random
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

class LastFmTrackRecommenderTests {

    private val apiKey = "test-lastfm-key"
    private val baseUrl = "https://ws.audioscrobbler.com"
    private val builder = RestClient.builder()
    private val server = MockRestServiceServer.bindTo(builder).build()

    private fun recommender(random: Random = Random(1)) = LastFmTrackRecommender(
        LastFmProperties(baseUrl = baseUrl, apiKey = apiKey),
        LastFmTagMapper(random),
        builder,
    )

    private fun weather(condition: WeatherCondition) = Weather(condition, 10.0, "Seoul", "", "")

    private fun respondJson(json: String) {
        server.expect(requestTo(startsWith("$baseUrl/2.0/"))).andRespond(withSuccess(json, MediaType.APPLICATION_JSON))
    }

    @Test
    fun `요청 파라미터를 보내고 응답을 정제된 곡 목록으로 변환한다`() {
        val recommender = recommender()
        server.expect(requestTo(startsWith("$baseUrl/2.0/")))
            .andExpect(method(HttpMethod.GET))
            .andExpect(queryParam("method", "tag.gettoptracks"))
            .andExpect(queryParam("tag", "pop")) // unknown -> pop 고정 (WTR-004)
            .andExpect(queryParam("limit", "20"))
            .andExpect(queryParam("api_key", apiKey))
            .andExpect(queryParam("format", "json"))
            .andRespond(
                withSuccess(
                    """
                    {"tracks": {"track": [
                      {"name": "Song A", "artist": {"name": "Artist A", "mbid": "", "url": "u"}, "mbid": "mbid-a", "url": "u",
                       "image": [{"#text": "http://img/small.png", "size": "small"}, {"#text": "http://img/xl.png", "size": "extralarge"}]},
                      {"name": "Song B", "artist": {"name": "Artist B"}, "mbid": "",
                       "image": [{"#text": "https://x/2a96cbd8b46e442fc41c2b86b821562f.png", "size": "extralarge"}]}
                    ], "@attr": {"tag": "pop"}}}
                    """.trimIndent(),
                    MediaType.APPLICATION_JSON,
                ),
            )

        val tracks = recommender.recommend(weather(WeatherCondition.UNKNOWN), 20)

        assertEquals(2, tracks.size)
        assertEquals("mbid-a", tracks[0].id)
        assertEquals("https://img/xl.png", tracks[0].imageUrl)
        assertEquals(LastFmTrackNormalizer.deterministicId("artist b|song b"), tracks[1].id)
        assertNull(tracks[1].imageUrl)
        server.verify()
    }

    @Test
    fun `공백이 있는 태그는 URL 인코딩되어 전달된다`() {
        val expectedTag = LastFmTagMapper(Random(3)).map(WeatherCondition.ATMOSPHERE)
        val recommender = recommender(Random(3))
        server.expect(requestTo(startsWith("$baseUrl/2.0/")))
            .andExpect(
                RequestMatcher { request ->
                    val query = request.uri.rawQuery
                    assertTrue(query.contains("tag=" + expectedTag.replace(" ", "%20")), "인코딩된 태그가 없음: $query")
                },
            )
            .andRespond(
                withSuccess("""{"tracks": {"track": [{"name": "S", "artist": {"name": "A"}}]}}""", MediaType.APPLICATION_JSON),
            )

        recommender.recommend(weather(WeatherCondition.ATMOSPHERE), 20)

        server.verify()
    }

    @Test
    fun `결과가 1곡이면 객체 하나로 와도 목록으로 받는다`() {
        respondJson("""{"tracks": {"track": {"name": "Only", "artist": {"name": "One"}}}}""")

        val tracks = recommender().recommend(weather(WeatherCondition.CLEAR), 20)

        assertEquals(listOf("Only"), tracks.map { it.title })
    }

    @Test
    fun `limit보다 많이 오면 limit까지만 돌려준다`() {
        respondJson(
            """{"tracks": {"track": [
                {"name": "1", "artist": {"name": "A"}}, {"name": "2", "artist": {"name": "A"}}, {"name": "3", "artist": {"name": "A"}}
            ]}}""",
        )

        val tracks = recommender().recommend(weather(WeatherCondition.CLEAR), 2)

        assertEquals(listOf("1", "2"), tracks.map { it.title })
    }

    @Test
    fun `HTTP 200이어도 에러 본문이면 도메인 에러가 되고 메시지에 키가 없다`() {
        respondJson("""{"error": 6, "message": "Tag not found"}""")

        val e = assertFailsWith<SourceUnavailableException> { recommender().recommend(weather(WeatherCondition.CLEAR), 20) }

        assertEquals(SourceKind.TRACKS, e.kind)
        assertEquals("lastfm", e.source)
        assertTrue(e.reason.contains("6"))
        assertFalse(e.message!!.contains(apiKey), "예외 메시지에 API 키가 노출되면 안 된다 (COM-005)")
    }

    @Test
    fun `정제 후 0곡이면 도메인 에러가 된다`() {
        respondJson("""{"tracks": {"track": [{"name": "", "artist": {"name": "A"}}, {"name": "S", "artist": {"name": " "}}]}}""")

        val e = assertFailsWith<SourceUnavailableException> { recommender().recommend(weather(WeatherCondition.CLEAR), 20) }

        assertEquals("정제 후 0곡", e.reason)
    }

    @Test
    fun `5xx 응답은 도메인 에러가 된다`() {
        server.expect(requestTo(startsWith("$baseUrl/2.0/"))).andRespond(withStatus(HttpStatus.SERVICE_UNAVAILABLE))

        val e = assertFailsWith<SourceUnavailableException> { recommender().recommend(weather(WeatherCondition.CLEAR), 20) }

        assertTrue(e.reason.contains("503"))
    }
}
