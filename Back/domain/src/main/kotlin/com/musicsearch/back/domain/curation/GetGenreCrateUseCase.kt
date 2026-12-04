package com.musicsearch.back.domain.curation

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.recommendation.CatalogSnapshotHolder
import com.musicsearch.back.domain.recommendation.CatalogTrack
import com.musicsearch.back.domain.recommendation.GenreGraph
import com.musicsearch.back.domain.recommendation.GenreId
import com.musicsearch.back.domain.recommendation.RecommendationSettings
import com.musicsearch.back.domain.recommendation.Scored
import com.musicsearch.back.domain.recommendation.TrackSelector
import com.musicsearch.back.domain.track.MusicApp

/**
 * 세부장르 크레이트를 만든다 (REC-001-D, MAP-002).
 *
 * 검증 -> 장르 찾기 -> 캐시 Hit면 반환 -> 그 장르 곡을 인기도 감쇄로 점수화 -> [TrackSelector]로 크레이트 순서
 * -> 앞 [TRACK_LIMIT]곡과 같은 순서의 고유 앨범 [ALBUM_LIMIT]건 -> 곡과 앨범 대표곡을 한 번에 보강 -> 저장.
 */
class GetGenreCrateUseCase(
    private val genres: GenreGraph,
    private val snapshots: CatalogSnapshotHolder,
    private val selector: TrackSelector,
    private val settings: RecommendationSettings,
    private val enrichment: TrackEnrichment,
    private val cache: GenreCrateCache,
) {

    /**
     * @throws InvalidGenreIdException 장르 id가 공백이거나 [MAX_GENRE_ID_LENGTH]자를 넘을 때 (캐시를 거치지 않음)
     * @throws GenreNotFoundException 장르 사전에 없는 id
     * @throws SourceUnavailableException 그 장르 곡이 0곡일 때 (결과를 캐시하지 않음)
     */
    fun execute(genreId: String, app: MusicApp = MusicApp.DEFAULT): GenreCrate {
        if (genreId.isBlank()) throw InvalidGenreIdException("장르 id가 필요함")
        if (genreId.length > MAX_GENRE_ID_LENGTH) throw InvalidGenreIdException("장르 id가 너무 김")
        val genre = genres.find(genreId) ?: throw GenreNotFoundException(genreId)
        cache.get(genreId, app)?.let { return it }

        val ordered = selector.select(scoredTracksOf(genreId), Int.MAX_VALUE)
        if (ordered.isEmpty()) throw SourceUnavailableException(SourceKind.TRACKS, "crate", "장르 곡 0곡: $genreId")
        val tracks = ordered.take(TRACK_LIMIT)
        val albumTracks = ordered.filter { it.albumId != null && it.albumTitle != null }
            .distinctBy { it.albumId }
            .take(ALBUM_LIMIT)

        // 앨범 대표곡 중 곡 목록에 없는 것만 더해 한 번에 보강한다
        val toEnrich = (tracks + albumTracks).distinctBy { it.id }
        val enriched = enrichment.enrich(toEnrich.map(CatalogTrack::toTrack), app)
        val byId = toEnrich.map { it.id }.zip(enriched.tracks).toMap()

        val crate = GenreCrate(
            genreId = genre.id,
            genreName = genre.displayName,
            albums = albumTracks.map { CrateAlbum(it.albumId!!, it.albumTitle!!, it.artist, byId[it.id]?.imageUrl) },
            tracks = tracks.map { byId.getValue(it.id) },
        )
        cache.put(genreId, app, crate, CurationTtl.of(enriched))
        return crate
    }

    /** 곡 장르 이름의 id가 같으면 소속(유사도 1.0), 점수는 `1 × (1 − λ × 인기도)` */
    private fun scoredTracksOf(genreId: String): List<Scored> =
        snapshots.current().entries.asSequence()
            .map { it.track }
            .filter { track -> track.genres.any { GenreId.of(it) == genreId } }
            .map { Scored(it, 1.0 - settings.lambda * it.popularity) }
            .toList()

    companion object {
        const val MAX_GENRE_ID_LENGTH = 100
        const val TRACK_LIMIT = 20
        const val ALBUM_LIMIT = 10
    }
}
