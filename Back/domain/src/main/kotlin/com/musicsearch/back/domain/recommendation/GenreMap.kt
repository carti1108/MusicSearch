package com.musicsearch.back.domain.recommendation

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException

/**
 * 2D 장르 맵의 세부장르 하나 (MAP-001, REC-001-B).
 *
 * @property x 정규화 좌표 (-1~1)
 * @property parentIds 지도에 오른 계보만
 * @property neighborIds 유사도 상위 인접 세부장르, 유사도 순
 */
data class GenreMapNode(
    val id: String,
    val displayName: String,
    val categoryId: String,
    val x: Double,
    val y: Double,
    val parentIds: List<String>,
    val neighborIds: List<String>,
)

/** 서버 기동 시 한 번 계산해 메모리에 두는 2D 장르 맵. 노드는 id 순 */
data class GenreMap(val nodes: List<GenreMapNode>) {
    val isEmpty: Boolean get() = nodes.isEmpty()
}

/** `GET /api/v1/genres/map` (MAP-001). 계산은 기동 때 끝났고 여기서는 돌려주기만 한다 */
class GetGenreMapUseCase(private val map: GenreMap) {

    /** @throws SourceUnavailableException 활성 세부장르가 0건일 때 (TRACKS_UNAVAILABLE) */
    fun execute(): GenreMap {
        if (map.isEmpty) throw SourceUnavailableException(SourceKind.TRACKS, "genre-map", "활성 세부장르 없음")
        return map
    }
}
