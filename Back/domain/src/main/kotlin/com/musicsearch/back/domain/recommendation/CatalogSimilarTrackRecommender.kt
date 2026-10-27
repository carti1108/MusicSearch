package com.musicsearch.back.domain.recommendation

import com.musicsearch.back.domain.catalog.GenreOverrides
import com.musicsearch.back.domain.catalog.GenreSource
import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import com.musicsearch.back.domain.track.Track

/**
 * 카탈로그 기반 디깅 추천 (REC-001-E, REC-001-F).
 *
 * 유사도 = (1 − m − r) × 장르·결 유사도 + m × 무드 코사인 + r × 가수 연결망 점수([ArtistProfileRegistry.relationScores]),
 * m = [RecommendationSettings.moodWeightInSimilarity], r = [RecommendationSettings.relationWeightInSimilarity].
 */
class CatalogSimilarTrackRecommender(
    private val snapshots: CatalogSnapshotHolder,
    private val vectorizer: TrackVectorizer,
    private val genreSource: GenreSource,
    private val overrides: GenreOverrides,
    private val genreSimilarity: GenreSimilarity,
    private val scoring: ScoringPolicy,
    private val selector: TrackSelector,
    private val settings: RecommendationSettings,
    private val artists: ArtistProfileRegistry = ArtistProfileRegistry(emptyList()),
) : SimilarTrackRecommender {

    override fun recommend(title: String, artist: String, limit: Int): List<Track> {
        if (title.isBlank() || artist.isBlank()) throw InvalidSeedException("시드 곡명과 아티스트가 필요함")
        val snapshot = snapshots.current()
        val seedKey = TrackKey.of(title, artist)
        val seedGenres = resolveSeedGenres(snapshot, seedKey, title, artist)
        if (seedGenres.isEmpty()) throw unavailable("시드 장르 없음: $seedKey")

        val genreVector = vectorizer.genreVector(seedGenres)
        val moodVector = vectorizer.moodVector(seedGenres)
        val moodWeight = settings.moodWeightInSimilarity
        val relationWeight = settings.relationWeightInSimilarity
        val relations = artists.relationScores(artist)
        val candidates = snapshot.entries.map {
            val similarity = (1 - moodWeight - relationWeight) * genreSimilarity.similarity(genreVector, it.genreVector) +
                moodWeight * moodVector.cosine(it.moodVector) +
                relationWeight * (relations[it.track.artistKey] ?: 0.0)
            Scored(it.track, scoring.score(similarity, it.track.popularity))
        }
        // 시드와 키가 같은 곡(리마스터 등 ISRC만 다른 곡 포함)은 모두 뺀다
        val seedIds = snapshot.findAllByKey(seedKey).map { it.track.id }.toSet()
        val picked = selector.select(candidates, limit, exclude = seedIds)
        if (picked.isEmpty()) throw unavailable("시드와 비슷한 곡 없음: $seedKey")
        return picked.map(CatalogTrack::toTrack)
    }

    /**
     * ① 카탈로그 일치 곡의 장르 → ② 직접 지정 → ③ 가수 사전의 장르·결 → ④ 외부 곡 장르 실시간 조회 (REC-001-F).
     * ④의 재시도 여부는 조립할 때 넣는 [GenreSource]가 정한다(요청 경로는 재시도 없음).
     */
    private fun resolveSeedGenres(snapshot: CatalogSnapshot, seedKey: String, title: String, artist: String): Set<String> {
        snapshot.findByKey(seedKey)?.track?.genres?.takeIf { it.isNotEmpty() }?.let { return it }
        overrides.genresOf(title, artist).takeIf { it.isNotEmpty() }?.let { return it }
        artists.findByArtist(artist)?.let { it.genres + it.vibes }?.takeIf { it.isNotEmpty() }?.let { return it }
        return genreSource.recordingGenres(null, title, artist)
    }

    private fun unavailable(reason: String) = SourceUnavailableException(SourceKind.TRACKS, SOURCE, reason)

    private companion object {
        const val SOURCE = "catalog-similar"
    }
}
