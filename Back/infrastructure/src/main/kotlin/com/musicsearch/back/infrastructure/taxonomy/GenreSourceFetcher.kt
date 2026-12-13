package com.musicsearch.back.infrastructure.taxonomy

import org.springframework.web.client.RestClient

/**
 * MusicBrainz 장르 목록과 Wikidata 장르 관계를 받는다 (ADR-0021). 가져오기 도구에서만 쓰고 서버는 부르지 않는다.
 *
 * MusicBrainz는 초당 1회 제한이라 페이지 사이에 [MUSICBRAINZ_INTERVAL_MS]를 쉰다.
 * 요청이 실패하면 [MAX_ATTEMPTS]번까지 다시 시도하고, 그래도 실패하면 [IllegalStateException].
 */
class GenreSourceFetcher(
    private val restClient: RestClient = RestClient.builder().defaultHeader("User-Agent", USER_AGENT).build(),
    private val pause: (Long) -> Unit = Thread::sleep,
) {

    fun musicBrainzGenres(): List<MusicBrainzGenre> {
        val genres = mutableListOf<MusicBrainzGenre>()
        var offset = 0
        do {
            val page = GenreSourceParsers.musicBrainzPage(get("$MUSICBRAINZ_URL?limit=$PAGE_SIZE&offset=$offset&fmt=json", "application/json"))
            genres += page.genres
            offset += PAGE_SIZE
            if (offset < page.total) pause(MUSICBRAINZ_INTERVAL_MS)
        } while (offset < page.total && page.genres.isNotEmpty())
        return genres.distinctBy { it.id }
    }

    fun wikidataLinks(): List<WikidataGenreLink> {
        val body = restClient.post()
            .uri(WIKIDATA_URL)
            .header("Accept", "application/sparql-results+json")
            .header("Content-Type", "application/x-www-form-urlencoded")
            .body("query=" + java.net.URLEncoder.encode(WIKIDATA_QUERY, Charsets.UTF_8))
            .let { request -> retrying { request.retrieve().body(String::class.java).orEmpty() } }
        return GenreSourceParsers.wikidataLinks(body)
    }

    /** 최신 전체 덤프를 받으며 장르 관계만 읽고, 다 읽으면 내려받기를 끊는다 */
    fun musicBrainzDump(): MusicBrainzDump {
        val latest = get("$MUSICBRAINZ_DUMP_URL/LATEST", "text/plain").trim()
        check(latest.matches(Regex("[0-9]{8}-[0-9]{6}"))) { "MusicBrainz 덤프: LATEST 형식이 이상하다 '$latest'" }
        val client = java.net.http.HttpClient.newBuilder().followRedirects(java.net.http.HttpClient.Redirect.NORMAL).build()
        val request = java.net.http.HttpRequest.newBuilder(java.net.URI.create("$MUSICBRAINZ_DUMP_URL/$latest/mbdump.tar.bz2"))
            .header("User-Agent", USER_AGENT)
            .build()
        val response = client.send(request, java.net.http.HttpResponse.BodyHandlers.ofInputStream())
        check(response.statusCode() == 200) { "MusicBrainz 덤프: HTTP ${response.statusCode()}" }
        return response.body().use(MusicBrainzDumpReader::read)
    }

    /**
     * 영어 Wikipedia 장르 문서의 정보 상자를 원본 그대로 받는다 (ADR-0022). 문서 제목은 Wikidata 사이트링크에서 온다.
     * 사이트링크가 리다이렉트인 장르의 문서(넘어간 문서)는 그 장르 것이 아니라 버리고, 링크 대상의 리다이렉트를 따로 푼다.
     */
    fun wikipediaSnapshot(): WikipediaSnapshot {
        val titles = sparql(WIKIPEDIA_TITLES_QUERY).path("results").path("bindings")
            .groupBy({ it.path("title").path("value").asText() }, { it.path("mb").path("value").asText() })
            .mapValues { it.value.distinct().sorted() }
        val pages = titles.keys.sorted().chunked(WIKIPEDIA_BATCH).flatMap { batch ->
            val root = wikipediaQuery(mapOf("prop" to "revisions", "rvprop" to "content", "rvslots" to "main", "titles" to batch.joinToString("|")))
            root.path("query").path("pages").mapNotNull { page ->
                val title = page.path("title").asText()
                if (title !in titles) return@mapNotNull null
                val text = page.path("revisions").path(0).path("slots").path("main").path("content").asText()
                WikipediaInfoboxParser.parse(text)?.let { WikipediaPage(title, it) }
            }
        }.distinctBy { it.title }
        val targets = pages.flatMap { p -> p.links.origins + p.links.subgenres + p.links.derivatives + p.links.fusions }.distinct()
        val redirects = resolveRedirects(targets).filter { (from, to) -> from != to }
        return WikipediaSnapshot(titles.toSortedMap(), redirects.toSortedMap(), pages.sortedBy { it.title })
    }

    private fun resolveRedirects(titles: List<String>): Map<String, String> = titles.chunked(WIKIPEDIA_BATCH).flatMap { batch ->
        val query = wikipediaQuery(mapOf("titles" to batch.joinToString("|"))).path("query")
        val normalized = query.path("normalized").associate { it.path("from").asText() to it.path("to").asText() }
        val redirects = query.path("redirects").associate { it.path("from").asText() to it.path("to").asText() }
        batch.map { title -> val n = normalized[title] ?: title; title to (redirects[n] ?: n) }
    }.toMap()

    private fun wikipediaQuery(params: Map<String, String>): com.fasterxml.jackson.databind.JsonNode {
        val form = (params + mapOf("action" to "query", "redirects" to "1", "format" to "json", "formatversion" to "2"))
            .entries.joinToString("&") { (k, v) -> "$k=" + java.net.URLEncoder.encode(v, Charsets.UTF_8) }
        val body = retrying(WIKIPEDIA_RETRY_BACKOFF_MS) {
            restClient.post().uri(WIKIPEDIA_API_URL)
                .header("Content-Type", "application/x-www-form-urlencoded")
                .body(form).retrieve().body(String::class.java).orEmpty()
        }
        pause(WIKIPEDIA_INTERVAL_MS)
        return com.fasterxml.jackson.module.kotlin.jacksonObjectMapper().readTree(body)
    }

    private fun sparql(query: String): com.fasterxml.jackson.databind.JsonNode {
        val body = retrying {
            restClient.post().uri(WIKIDATA_URL)
                .header("Accept", "application/sparql-results+json")
                .header("Content-Type", "application/x-www-form-urlencoded")
                .body("query=" + java.net.URLEncoder.encode(query, Charsets.UTF_8))
                .retrieve().body(String::class.java).orEmpty()
        }
        return com.fasterxml.jackson.module.kotlin.jacksonObjectMapper().readTree(body)
    }

    private fun get(url: String, accept: String): String = retrying {
        restClient.get().uri(url).header("Accept", accept).retrieve().body(String::class.java).orEmpty()
    }

    private fun <T> retrying(backoffMs: Long = RETRY_BACKOFF_MS, call: () -> T): T {
        var last: Exception? = null
        repeat(MAX_ATTEMPTS) { attempt ->
            try {
                return call()
            } catch (e: Exception) {
                last = e
                if (attempt < MAX_ATTEMPTS - 1) pause(backoffMs * (attempt + 1))
            }
        }
        throw IllegalStateException("장르 출처 요청 실패 (${MAX_ATTEMPTS}회): $last", last)
    }

    companion object {
        /** 개인 정보 없는 일반 이름 */
        const val USER_AGENT = "musicsearch-genre-import/1.0"
        const val MUSICBRAINZ_URL = "https://musicbrainz.org/ws/2/genre/all"
        const val MUSICBRAINZ_DUMP_URL = "https://data.metabrainz.org/pub/musicbrainz/data/fullexport"
        const val WIKIPEDIA_API_URL = "https://en.wikipedia.org/w/api.php"
        /** 본문을 받는 요청이 무거워 한 번에 적게, 천천히 보낸다 (Wikimedia API 요청 제한) */
        const val WIKIPEDIA_BATCH = 20
        const val WIKIPEDIA_INTERVAL_MS = 1_500L
        const val WIKIPEDIA_RETRY_BACKOFF_MS = 30_000L
        const val WIKIDATA_URL = "https://query.wikidata.org/sparql"
        const val PAGE_SIZE = 100
        const val MUSICBRAINZ_INTERVAL_MS = 1_100L
        const val MAX_ATTEMPTS = 3
        const val RETRY_BACKOFF_MS = 5_000L

        /** MusicBrainz 장르(P8052)의 영어 Wikipedia 문서 제목 */
        val WIKIPEDIA_TITLES_QUERY = """
            SELECT ?mb ?title WHERE {
              ?g wdt:P8052 ?mb .
              ?a schema:about ?g ; schema:isPartOf <https://en.wikipedia.org/> ; schema:name ?title .
            }
        """.trimIndent()

        /**
         * 양 끝이 모두 MusicBrainz 장르(P8052)인 P279(상위)·P737(영향) 연결.
         * 바로 위 상위 장르가 MusicBrainz 장르가 아니면(예: deconstructed club → experimental club music)
         * 그 위로 P279를 따라 올라가 만나는 MusicBrainz 장르를 상위 장르로 본다.
         */
        val WIKIDATA_QUERY = """
            SELECT DISTINCT ?from ?to ?kind WHERE {
              { ?g wdt:P8052 ?from ; wdt:P279 ?p . ?p wdt:P8052 ?to . BIND("parent" AS ?kind) }
              UNION
              { ?g wdt:P8052 ?from ; wdt:P279 ?mid .
                FILTER NOT EXISTS { ?mid wdt:P8052 ?midMbid }
                FILTER NOT EXISTS { ?g wdt:P279 ?direct . ?direct wdt:P8052 ?directMbid }
                ?mid wdt:P279+ ?p . ?p wdt:P8052 ?to . BIND("parent" AS ?kind) }
              UNION
              { ?g wdt:P8052 ?from ; wdt:P737 ?p . ?p wdt:P8052 ?to . BIND("influence" AS ?kind) }
            }
        """.trimIndent()
    }
}
