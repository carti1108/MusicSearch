package com.musicsearch.back.infrastructure.apple

import com.musicsearch.back.domain.catalog.ArtistRank
import com.musicsearch.back.domain.catalog.ChartEntry
import com.musicsearch.back.domain.catalog.SourcedTrack
import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.recommendation.ArtistProfile
import org.hamcrest.Matchers.startsWith
import org.springframework.http.HttpStatus
import org.springframework.http.MediaType
import org.springframework.test.web.client.MockRestServiceServer
import org.springframework.test.web.client.match.MockRestRequestMatchers.queryParam
import org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo
import org.springframework.test.web.client.response.MockRestResponseCreators.withException
import org.springframework.test.web.client.response.MockRestResponseCreators.withStatus
import org.springframework.test.web.client.response.MockRestResponseCreators.withSuccess
import org.springframework.web.client.RestClient
import java.io.IOException
import java.time.Duration
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

class AppleTrackSourcesTests {

    private val builder = RestClient.builder()
    private val server = MockRestServiceServer.bindTo(builder).build()

    // 실제 RSS 응답 일부 (2026-10)
    private fun chart(vararg songs: Triple<String, String, String>) = """
        {"feed": {"title": "Top Songs", "results": [
          ${songs.joinToString(",") { (name, artist, genre) ->
            """{"artistName": "$artist", "id": "1", "name": "$name", "releaseDate": "2026-09-12", "kind": "songs",
                "genres": [{"genreId": "14", "name": "$genre", "url": "https://itunes.apple.com/"}, {"genreId": "34", "name": "Music"}]}"""
          }}
        ]}}
    """.trimIndent()

    private fun chartSource(countries: List<String>) =
        AppleChartTrackSource(builder, "https://rss.example.com", countries, size = 2)

    @Test
    fun `국가별 차트 순위를 ChartEntry로 담는다`() {
        server.expect(requestTo("https://rss.example.com/api/v2/us/music/most-played/2/songs.json"))
            .andRespond(withSuccess(chart(Triple("Song A", "Artist A", "Pop"), Triple("Song B", "Artist B", "Hip-Hop/Rap")), MediaType.APPLICATION_JSON))

        val tracks = chartSource(listOf("us")).fetch()

        assertEquals(
            listOf(
                SourcedTrack("Song A", "Artist A", null, "2026-09-12", setOf("Pop"), ChartEntry("us", 1)),
                SourcedTrack("Song B", "Artist B", null, "2026-09-12", setOf("Hip-Hop/Rap"), ChartEntry("us", 2)),
            ),
            tracks,
        )
    }

    @Test
    fun `한 국가가 503이어도 나머지 국가 곡은 돌려준다`() {
        server.expect(requestTo(startsWith("https://rss.example.com/api/v2/us/"))).andRespond(withStatus(HttpStatus.SERVICE_UNAVAILABLE))
        server.expect(requestTo(startsWith("https://rss.example.com/api/v2/kr/")))
            .andRespond(withSuccess(chart(Triple("Song K", "Artist K", "K-Pop")), MediaType.APPLICATION_JSON))

        val tracks = chartSource(listOf("us", "kr")).fetch()

        assertEquals(listOf(ChartEntry("kr", 1)), tracks.map { it.chart })
    }

    @Test
    fun `모든 국가가 실패하면 TRACKS 소스 실패다`() {
        server.expect(requestTo(startsWith("https://rss.example.com/api/v2/us/"))).andRespond(withStatus(HttpStatus.SERVICE_UNAVAILABLE))

        val e = assertFailsWith<SourceUnavailableException> { chartSource(listOf("us")).fetch() }
        assertEquals(SourceKind.TRACKS, e.kind)
        assertEquals("apple-chart", e.source)
    }

    // --- iTunes Search ---

    // iTunes Search는 Content-Type이 text/javascript라서 문자열로 받아 파싱한다
    private val itunesBody = """
        {"resultCount": 3, "results": [
          {"wrapperType": "track", "kind": "song", "artistName": "Daft Punk", "trackName": "Get Lucky (feat. Pharrell Williams)",
           "releaseDate": "2013-04-19T12:00:00Z", "primaryGenreName": "Dance"},
          {"wrapperType": "track", "kind": "song", "artistName": "Daft Punk Tribute Band", "trackName": "Get Lucky",
           "releaseDate": "2014-01-01T12:00:00Z", "primaryGenreName": "Pop"},
          {"wrapperType": "track", "kind": "song", "artistName": "Daft Punk feat. Julian Casablancas", "trackName": "Instant Crush",
           "releaseDate": "2013-05-17T12:00:00Z", "primaryGenreName": "Electronic"}
        ]}
    """.trimIndent()

    private fun itunesSource(artists: List<ArtistProfile>, perArtist: Int = 30) = ITunesArtistTrackSource(
        builder, "https://itunes.example.com", artists = artists, perArtist = perArtist, minInterval = Duration.ZERO,
    )

    private val daftPunk = ArtistProfile("Daft Punk", genres = setOf("french house"))

    @Test
    fun `가수의 스토어에서 artistTerm으로 넉넉히 검색한다`() {
        server.expect(requestTo(startsWith("https://itunes.example.com/search")))
            .andExpect(queryParam("term", "%EA%B2%80%EC%A0%95%EC%B9%98%EB%A7%88"))
            .andExpect(queryParam("entity", "song"))
            .andExpect(queryParam("attribute", "artistTerm"))
            .andExpect(queryParam("country", "jp"))
            .andExpect(queryParam("limit", "200"))
            .andRespond(withSuccess("""{"resultCount": 0, "results": []}""", MediaType.parseMediaType("text/javascript")))

        itunesSource(listOf(ArtistProfile("검정치마", store = "jp"))).fetch()

        server.verify()
    }

    @Test
    fun `아티스트 이름의 더하기와 중괄호도 값 그대로 보낸다`() {
        server.expect(requestTo(startsWith("https://itunes.example.com/search")))
            .andExpect(queryParam("term", "A%2BB%20%7Bx%7D"))
            .andRespond(withSuccess("""{"resultCount": 0, "results": []}""", MediaType.APPLICATION_JSON))

        itunesSource(listOf(ArtistProfile("A+B {x}"))).fetch()

        server.verify()
    }

    @Test
    fun `다른 가수 곡은 버리고 iTunes 장르에 사전 장르와 결을 더하고 검색 순서를 담는다`() {
        server.expect(requestTo(startsWith("https://itunes.example.com/search")))
            .andRespond(withSuccess(itunesBody, MediaType.parseMediaType("text/javascript")))

        val tracks = itunesSource(listOf(daftPunk)).fetch()

        assertEquals(listOf("Get Lucky (feat. Pharrell Williams)", "Instant Crush"), tracks.map { it.title })
        assertEquals(
            SourcedTrack(
                "Get Lucky (feat. Pharrell Williams)", "Daft Punk", null, "2013-04-19",
                setOf("Dance", "french house"), null, ArtistRank(1, 2),
            ),
            tracks.first(),
        )
        assertEquals(ArtistRank(2, 2), tracks.last().artistRank)
    }

    @Test
    fun `iTunes의 collectionId와 collectionName을 앨범 id와 제목으로 담는다`() {
        val body = """
            {"resultCount": 2, "results": [
              {"kind": "song", "artistName": "Daft Punk", "trackName": "Get Lucky", "primaryGenreName": "Dance",
               "collectionId": 617154241, "collectionName": "Random Access Memories"},
              {"kind": "song", "artistName": "Daft Punk", "trackName": "One More Time", "primaryGenreName": "Dance"}
            ]}
        """.trimIndent()
        server.expect(requestTo(startsWith("https://itunes.example.com/search")))
            .andRespond(withSuccess(body, MediaType.parseMediaType("text/javascript")))

        val tracks = itunesSource(listOf(daftPunk)).fetch()

        assertEquals(
            listOf("617154241" to "Random Access Memories", null to null),
            tracks.map { it.albumId to it.albumTitle },
        )
    }

    @Test
    fun `별칭으로 적힌 곡도 받고 같은 곡의 다른 판은 처음 자리에 깔끔한 제목으로 합친 뒤 앞에서 perArtist곡만 쓴다`() {
        val body = """
            {"results": [
              {"kind": "song", "artistName": "The Black Skirts", "trackName": "EVERYTHING (Remastered)", "primaryGenreName": "K-Pop"},
              {"kind": "song", "artistName": "검정치마", "trackName": "Everything", "primaryGenreName": "K-Pop"},
              {"kind": "song", "artistName": "검정치마", "trackName": "Antifreeze", "primaryGenreName": "K-Pop"},
              {"kind": "song", "artistName": "검정치마", "trackName": "Hollywood", "primaryGenreName": "K-Pop"}
            ]}
        """.trimIndent()
        server.expect(requestTo(startsWith("https://itunes.example.com/search")))
            .andRespond(withSuccess(body, MediaType.parseMediaType("text/javascript; charset=utf-8")))

        val profile = ArtistProfile("검정치마", aliases = setOf("The Black Skirts"))
        val tracks = itunesSource(listOf(profile), perArtist = 2).fetch()

        assertEquals(listOf("Everything", "Antifreeze"), tracks.map { it.title })
        assertEquals("The Black Skirts", tracks.first().artist) // 처음 나온 판의 가수 표기
    }

    @Test
    fun `아티스트 하나가 실패해도 나머지는 받는다`() {
        server.expect(requestTo(startsWith("https://itunes.example.com/search"))).andRespond(withStatus(HttpStatus.SERVICE_UNAVAILABLE))
        server.expect(requestTo(startsWith("https://itunes.example.com/search")))
            .andRespond(withSuccess(itunesBody, MediaType.parseMediaType("text/javascript")))

        val tracks = itunesSource(listOf(ArtistProfile("Broken"), daftPunk)).fetch()

        assertEquals(2, tracks.size)
    }

    @Test
    fun `연결 오류는 한 번 다시 시도하고 HTTP 오류는 다시 시도하지 않는다`() {
        server.expect(requestTo(startsWith("https://itunes.example.com/search"))).andRespond(withException(IOException("timeout")))
        server.expect(requestTo(startsWith("https://itunes.example.com/search")))
            .andRespond(withSuccess(itunesBody, MediaType.parseMediaType("text/javascript")))
        server.expect(requestTo(startsWith("https://itunes.example.com/search"))).andRespond(withStatus(HttpStatus.NOT_FOUND))

        val tracks = itunesSource(listOf(daftPunk, ArtistProfile("Gone"))).fetch()

        assertEquals(2, tracks.size)
        server.verify() // 404 가수는 한 번만 불렀다
    }

    @Test
    fun `모든 아티스트가 실패하면 TRACKS 소스 실패다`() {
        server.expect(requestTo(startsWith("https://itunes.example.com/search"))).andRespond(withStatus(HttpStatus.FORBIDDEN))

        val e = assertFailsWith<SourceUnavailableException> { itunesSource(listOf(ArtistProfile("Nobody"))).fetch() }
        assertEquals("itunes-search", e.source)
    }

    @Test
    fun `호출 사이에 최소 간격을 기다린다`() {
        repeat(2) {
            server.expect(requestTo(startsWith("https://itunes.example.com/search")))
                .andRespond(withSuccess("""{"resultCount": 0, "results": []}""", MediaType.APPLICATION_JSON))
        }
        val waits = mutableListOf<Duration>()
        val source = ITunesArtistTrackSource(
            builder, "https://itunes.example.com", listOf(ArtistProfile("A"), ArtistProfile("B")), 50, Duration.ofSeconds(3),
            sleeper = { waits += it },
        )

        source.fetch()

        assertEquals(listOf(Duration.ofSeconds(3)), waits) // 첫 호출 전에는 기다리지 않는다
    }

    // --- 디깅 시드 장르 (iTunes) ---

    private val genreSource = ITunesGenreSource(builder, "https://itunes.example.com", "us")

    @Test
    fun `곡명과 아티스트로 검색해 같은 곡의 장르를 준다`() {
        server.expect(requestTo(startsWith("https://itunes.example.com/search")))
            .andExpect(queryParam("term", "Get%20Lucky%20Daft%20Punk"))
            .andExpect(queryParam("entity", "song"))
            .andRespond(withSuccess(itunesBody, MediaType.parseMediaType("text/javascript")))

        // feat. 표기는 정규화 키에서 무시된다
        assertEquals(setOf("Dance"), genreSource.recordingGenres(null, "Get Lucky", "Daft Punk"))
        server.verify()
    }

    @Test
    fun `같은 곡이 없으면 빈 집합이다`() {
        server.expect(requestTo(startsWith("https://itunes.example.com/search")))
            .andRespond(withSuccess(itunesBody, MediaType.parseMediaType("text/javascript")))

        assertEquals(emptySet(), genreSource.recordingGenres(null, "One More Time", "Daft Punk"))
    }

    @Test
    fun `iTunes 호출이 실패하면 TRACKS 소스 실패다`() {
        server.expect(requestTo(startsWith("https://itunes.example.com/search"))).andRespond(withStatus(HttpStatus.SERVICE_UNAVAILABLE))

        val e = assertFailsWith<SourceUnavailableException> { genreSource.recordingGenres(null, "Get Lucky", "Daft Punk") }
        assertEquals("itunes-genre", e.source)
    }
}
