package com.musicsearch.back.domain.catalog

import com.musicsearch.back.domain.common.SourceUnavailableException

/** 차트 순위 (1부터) */
data class ChartEntry(val country: String, val rank: Int)

/** 가수별 검색 결과 안의 순서 (1부터, 전체 [of]곡 중). 차트 밖 곡 인기도에 쓴다 (REC-001-B) */
data class ArtistRank(val rank: Int, val of: Int)

/**
 * 수집원이 준 곡 하나 (REC-001 3절).
 *
 * @property sourceGenres 수집원의 장르 이름 (Apple 장르 등)
 * @property chart 차트에서 온 곡이면 순위, 아니면 null
 * @property artistRank 가수별 검색에서 온 곡이면 그 가수 곡 중 순서, 아니면 null
 * @property albumId 수집원의 앨범 id. 모르면 null
 * @property albumTitle 수집원의 앨범 제목. 모르면 null
 */
data class SourcedTrack(
    val title: String,
    val artist: String,
    val isrc: String?,
    val releaseDate: String?,
    val sourceGenres: Set<String>,
    val chart: ChartEntry?,
    val artistRank: ArtistRank? = null,
    val albumId: String? = null,
    val albumTitle: String? = null,
)

/** 카탈로그 곡 수집원 (Apple 차트 RSS, iTunes Search 등) */
interface TrackSource {
    /** 로그와 [RefreshCatalogUseCase.RefreshReport.failedSources]에 쓰는 이름 */
    val name: String

    /** @throws SourceUnavailableException 수집원 전체를 쓸 수 없을 때 */
    fun fetch(): List<SourcedTrack>
}
