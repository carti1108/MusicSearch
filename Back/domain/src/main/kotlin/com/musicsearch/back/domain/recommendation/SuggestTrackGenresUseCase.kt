package com.musicsearch.back.domain.recommendation

import com.musicsearch.back.domain.catalog.GenreOverrides
import com.musicsearch.back.domain.catalog.GenreSource
import com.musicsearch.back.domain.common.SourceUnavailableException

/**
 * 곡·앨범 아카이브 기록 때 세부장르를 제안한다 (REC-001-E, ARC-015).
 *
 * ① 카탈로그(같은 곡 → 같은 앨범) → ② 장르 직접 지정 표 → ③ 가수 사전 → ④ iTunes 장르(재시도 없음) 순서로 찾고,
 * 장르 사전에 있는 세부장르가 1개 이상 나온 첫 단계의 결과를 id 순으로 준다. 어디에도 없으면 빈 목록이다.
 * ④가 실패해도 미일치로 본다. 제안은 보조 기능이고 사용자가 직접 고를 수 있기 때문이다.
 */
class SuggestTrackGenresUseCase(
    private val genres: GenreGraph,
    private val snapshots: CatalogSnapshotHolder,
    private val overrides: GenreOverrides,
    private val artists: ArtistProfileRegistry,
    private val genreSource: GenreSource,
) {

    /** @throws InvalidSeedException 곡명이나 가수가 공백이거나 [MAX_INPUT_LENGTH]자를 넘을 때 */
    fun execute(title: String, artist: String): List<GenreNode> {
        if (title.isBlank() || artist.isBlank()) throw InvalidSeedException("곡명과 가수가 필요함")
        if (title.length > MAX_INPUT_LENGTH || artist.length > MAX_INPUT_LENGTH) throw InvalidSeedException("곡명이나 가수가 너무 김")

        val stages = sequenceOf(
            { catalogGenres(title, artist) },
            { overrides.genresOf(title, artist) },
            { artists.findByArtist(artist)?.genres.orEmpty() },
            { itunesGenres(title, artist) },
        )
        return stages.map { stage -> dictionaryGenres(stage()) }.firstOrNull { it.isNotEmpty() }.orEmpty()
    }

    private fun catalogGenres(title: String, artist: String): Set<String> {
        val snapshot = try {
            snapshots.current()
        } catch (e: SourceUnavailableException) {
            return emptySet() // 카탈로그가 비어 있으면 다음 단계로
        }
        snapshot.findByKey(TrackKey.of(title, artist))?.let { return it.track.genres }
        return snapshot.findAllByAlbumKey(TrackKey.of(title, artist)).flatMap { it.track.genres }.toSet()
    }

    // 실패 이유는 iTunes 어댑터가 로그로 남긴다
    private fun itunesGenres(title: String, artist: String): Set<String> = try {
        genreSource.recordingGenres(null, title, artist)
    } catch (e: SourceUnavailableException) {
        emptySet()
    }

    private fun dictionaryGenres(names: Set<String>): List<GenreNode> =
        names.map(GenreId::of).distinct().mapNotNull(genres::find).sortedBy { it.id }

    companion object {
        const val MAX_INPUT_LENGTH = 200
    }
}
