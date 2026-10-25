package com.musicsearch.back.domain.catalog

import com.musicsearch.back.domain.common.SourceUnavailableException

/** 차트 순위 (1부터) */
data class ChartEntry(val country: String, val rank: Int)

/**
 * 수집원이 준 곡 하나 (REC-001 3절).
 *
 * @property sourceGenres 수집원의 장르 이름 (Apple 장르 등). MusicBrainz 장르가 없을 때만 쓴다
 * @property chart 차트에서 온 곡이면 순위, 아니면 null
 */
data class SourcedTrack(
    val title: String,
    val artist: String,
    val isrc: String?,
    val releaseDate: String?,
    val sourceGenres: Set<String>,
    val chart: ChartEntry?,
)

/** 카탈로그 곡 수집원 (Apple 차트 RSS, iTunes Search 등) */
interface TrackSource {
    /** 로그와 [RefreshCatalogUseCase.RefreshReport.failedSources]에 쓰는 이름 */
    val name: String

    /** @throws SourceUnavailableException 수집원 전체를 쓸 수 없을 때 */
    fun fetch(): List<SourcedTrack>
}
