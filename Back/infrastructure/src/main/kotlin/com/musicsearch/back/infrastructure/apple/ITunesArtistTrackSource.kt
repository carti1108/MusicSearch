package com.musicsearch.back.infrastructure.apple

import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import com.musicsearch.back.domain.catalog.ArtistRank
import com.musicsearch.back.domain.catalog.SourcedTrack
import com.musicsearch.back.domain.catalog.TrackSource
import com.musicsearch.back.domain.catalog.TrackTitleRules
import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.recommendation.ArtistProfile
import com.musicsearch.back.domain.recommendation.TrackKey
import org.slf4j.LoggerFactory
import org.springframework.web.client.ResourceAccessException
import org.springframework.web.client.RestClient
import java.time.Duration

/**
 * 가수 사전의 가수마다 iTunes Search로 곡을 받는 수집원 (REC-001 3절, ADR-0012).
 *
 * 가수의 스토어(`country`)에서 가수명으로 검색(`attribute=artistTerm`)해 넉넉히 받은 뒤,
 * 가수가 이름·별칭과 같은 곡(정규화 키 기준, feat 표기 무시)만 남기고, 같은 곡(정규화 키)은 처음 나온 자리에 하나로 합쳐 앞에서 [perArtist]곡을 쓴다.
 * 합칠 때 표시 제목은 꼬리 없는 제목 → 짧은 제목이다(REC-001 같은 곡 판정).
 * 곡 장르는 iTunes 장르 + 사전의 `genres`이고, 검색 순서를 [ArtistRank]로 담는다.
 * 연결 오류(시간 초과 등)는 [minInterval] 뒤 한 번 더 시도한다. HTTP 오류는 다시 해도 같으므로 재시도하지 않는다.
 * 가수 하나의 실패는 건너뛰고, 모든 가수가 실패하면 소스 실패다.
 * iTunes Search 호출 제한(분당 약 20회) 때문에 호출 사이에 [minInterval]을 둔다. 한 번 수집은 가수 수 × 간격만큼 걸린다.
 */
class ITunesArtistTrackSource(
    restClientBuilder: RestClient.Builder,
    baseUrl: String,
    private val artists: List<ArtistProfile>,
    private val perArtist: Int,
    private val minInterval: Duration,
    private val sleeper: (Duration) -> Unit = { Thread.sleep(it.toMillis()) },
) : TrackSource {
    override val name = "itunes-search"

    private val restClient = restClientBuilder.baseUrl(baseUrl).build()
    private val mapper = jacksonObjectMapper()

    override fun fetch(): List<SourcedTrack> {
        val results = artists.mapIndexed { index, artist ->
            if (index > 0 && !minInterval.isZero) sleeper(minInterval)
            searchWithRetry(artist)
        }
        if (artists.isNotEmpty() && results.all { it == null }) {
            throw SourceUnavailableException(SourceKind.TRACKS, name, "모든 가수 검색 실패")
        }
        return results.filterNotNull().flatten()
    }

    private fun searchWithRetry(artist: ArtistProfile): List<SourcedTrack>? = try {
        search(artist)
    } catch (e: ResourceAccessException) {
        log.info("iTunes 연결 오류, 한 번 더 시도: artist={}, {}", artist.name, e.toString())
        if (!minInterval.isZero) sleeper(minInterval)
        runCatching { search(artist) }.onFailure { logFailure(artist, it) }.getOrNull()
    } catch (e: Exception) {
        logFailure(artist, e)
        null
    }

    private fun logFailure(artist: ArtistProfile, e: Throwable) =
        log.warn("iTunes 검색 실패: artist={}, store={}, {}", artist.name, artist.store, e.toString())

    private fun search(artist: ArtistProfile): List<SourcedTrack> {
        // Content-Type이 text/javascript라 문자열로 받아 직접 파싱한다
        val body = restClient.get()
            .uri { uri ->
                // 이름은 URI 변수로 넘겨 +, &, {} 같은 문자도 값 안에서 인코딩되게 한다
                uri.path("/search")
                    .queryParam("term", "{term}")
                    .queryParam("entity", "song")
                    .queryParam("attribute", "artistTerm")
                    .queryParam("limit", SEARCH_LIMIT)
                    .queryParam("country", artist.store)
                    .build(artist.name)
            }
            .retrieve()
            .body(String::class.java)
            .orEmpty()
        val keys = artist.keys
        val profileGenres = artist.genres
        val picked = mapper.readValue(body, ITunesSearchResponse::class.java).results
            .filter { it.kind == SONG && !it.trackName.isNullOrBlank() && it.artistName != null }
            .filter { TrackKey.ofArtist(it.artistName!!) in keys }
            // 이름·별칭 어느 쪽으로 적혀도 같은 곡이면 하나로 (LinkedHashMap이라 처음 나온 순서 유지)
            .groupBy { TrackKey.of(it.trackName!!, artist.name) }.values
            .map { versions -> versions.first().copy(trackName = cleanestTitle(versions.map { it.trackName!! })) }
            .take(perArtist)
        return picked.mapIndexed { index, it ->
            SourcedTrack(
                title = it.trackName!!,
                artist = it.artistName!!,
                isrc = null,
                releaseDate = it.releaseDate?.take(DATE_LENGTH),
                sourceGenres = setOfNotNull(it.primaryGenreName?.takeIf(String::isNotBlank)) + profileGenres,
                chart = null,
                artistRank = ArtistRank(index + 1, picked.size),
                albumId = it.collectionId?.toString(),
                albumTitle = it.collectionName?.takeIf(String::isNotBlank),
            )
        }
    }

    private fun cleanestTitle(titles: List<String>): String =
        titles.minWith(compareBy<String> { TrackTitleRules.hasVersionTail(it) }.thenBy { it.length })

    private companion object {
        const val SONG = "song"
        // 다른 가수 곡·같은 곡의 다른 판을 거르고도 perArtist곡이 남도록 넉넉히 받는다 (iTunes 최대 200)
        const val SEARCH_LIMIT = 200
        const val DATE_LENGTH = 10 // "2013-04-19T12:00:00Z" -> "2013-04-19"
        val log = LoggerFactory.getLogger(ITunesArtistTrackSource::class.java)
    }
}
