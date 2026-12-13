package com.musicsearch.back.infrastructure.table

import com.musicsearch.back.domain.recommendation.GenreLayout

/**
 * `genre-layout.json`: 세부장르 id → `[x, y]` (−1~1). 장르 사전을 만들 때 가져오기 도구가 쓴다 (REC-001-B, ADR-0023).
 *
 * 좌표가 두 개가 아니거나 −1~1을 벗어나면 [IllegalStateException]이라 서버 기동이 실패한다.
 */
data class GenreLayoutTable(val coordinates: Map<String, List<Double>> = emptyMap()) {

    fun toGenreLayout(): GenreLayout = GenreLayout(
        coordinates.mapValues { (id, point) ->
            check(point.size == 2) { "genre-layout: 좌표는 [x, y] 두 개여야 함 ($id)" }
            check(point.all { it.isFinite() && it in -1.0..1.0 }) { "genre-layout: 좌표가 -1~1 밖 ($id $point)" }
            point[0] to point[1]
        },
    )

    companion object {
        fun from(layout: GenreLayout) = GenreLayoutTable(
            layout.coordinates.toSortedMap().mapValues { (_, point) -> listOf(point.first, point.second) },
        )
    }
}
