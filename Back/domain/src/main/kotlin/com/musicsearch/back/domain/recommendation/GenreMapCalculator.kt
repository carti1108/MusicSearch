package com.musicsearch.back.domain.recommendation

import kotlin.math.abs

/**
 * 세부장르 유사도 가중치 (REC-001-B). 유사도 = 그래프 × [graphWeight] + 공출현 × [cooccurrenceWeight] + 연결망 × [networkWeight].
 *
 * @property maxNeighbors `neighborIds` 최대 개수
 */
data class GenreMapSettings(
    val graphWeight: Double = 0.40,
    val cooccurrenceWeight: Double = 0.40,
    val networkWeight: Double = 0.20,
    val maxNeighbors: Int = 6,
)

/** 세부장르 id → 2D 좌표 (−1~1). 장르 사전을 만들 때 미리 계산해 `genre-layout.json`에 둔다 (REC-001-B, ADR-0023) */
data class GenreLayout(val coordinates: Map<String, Pair<Double, Double>>)

/**
 * 장르 그래프와 가수 사전으로 2D 장르 맵을 계산한다 (REC-001-B, MAP-001).
 *
 * 지도에 오르는 세부장르는 장르 사전의 모든 세부장르다. 두 장르 중 하나라도 쓰는 가수가 없으면 유사도 = 그래프 점수다.
 * - 그래프 점수: [GenreGraph.graphScore]
 * - 공출현 점수: 두 장르를 쓰는 가수 집합의 Jaccard
 * - 연결망 점수: 두 장르의 가수 중 상대 장르의 다른 가수와 `related`로 이어진 가수의 비율
 *
 * 좌표([layout])는 거리 = 1 - 유사도로 [Tsne]에 넣고, 두 축 공통 최대 절댓값으로 나눠 -1~1에 맞춘다 (ADR-0023).
 */
class GenreMapCalculator(private val settings: GenreMapSettings = GenreMapSettings()) {

    /** 좌표만 계산한다. 장르 사전 생성 때 쓴다 */
    fun layout(graph: GenreGraph, artists: ArtistProfileRegistry): GenreLayout {
        val ids = graph.nodes.map { it.id }
        val similarity = similarityMatrix(graph, artists, ids)
        val coordinates = normalize(Tsne.project(Array(ids.size) { i -> DoubleArray(ids.size) { j -> 1.0 - similarity[i][j] } }))
        return GenreLayout(ids.zip(coordinates).toMap())
    }

    /** [layout]의 세부장르 목록이 그래프와 다르면 [IllegalStateException] */
    fun calculate(graph: GenreGraph, artists: ArtistProfileRegistry, layout: GenreLayout = layout(graph, artists)): GenreMap {
        val ids = graph.nodes.map { it.id }
        if (ids.isEmpty()) return GenreMap(emptyList())
        val missing = ids.filter { it !in layout.coordinates }
        val extra = layout.coordinates.keys.filter { graph.find(it) == null }.sorted()
        check(missing.isEmpty() && extra.isEmpty()) { "장르 맵: 좌표 파일이 장르 사전과 다름 (없음 ${missing.take(5)}, 남음 ${extra.take(5)})" }

        val similarity = similarityMatrix(graph, artists, ids)
        return GenreMap(
            ids.mapIndexed { i, id ->
                val node = graph.find(id)!!
                val (x, y) = layout.coordinates.getValue(id)
                GenreMapNode(
                    id = id,
                    displayName = node.displayName,
                    categoryId = node.categoryId,
                    x = x,
                    y = y,
                    parentIds = node.parentIds.sorted(),
                    neighborIds = neighbors(ids, similarity[i], i),
                )
            },
        )
    }

    private fun similarityMatrix(graph: GenreGraph, artists: ArtistProfileRegistry, ids: List<String>): Array<DoubleArray> {
        val artistsByGenre = artistsByGenre(graph, artists)
        val matrix = Array(ids.size) { DoubleArray(ids.size) }
        for (i in ids.indices) {
            matrix[i][i] = 1.0
            for (j in i + 1 until ids.size) {
                val value = similarity(graph, artists, artistsByGenre, ids[i], ids[j])
                matrix[i][j] = value
                matrix[j][i] = value
            }
        }
        return matrix
    }

    private fun artistsByGenre(graph: GenreGraph, artists: ArtistProfileRegistry): Map<String, Set<ArtistProfile>> {
        val pairs = artists.profiles.flatMap { p -> p.genres.map { GenreId.of(it) to p } }
        val unknown = pairs.map { it.first }.filter { graph.find(it) == null }.toSortedSet()
        check(unknown.isEmpty()) { "장르 맵: 장르 그래프에 없는 가수 장르 $unknown" }
        return pairs.groupBy({ it.first }, { it.second }).mapValues { it.value.toSet() }
    }

    private fun similarity(
        graph: GenreGraph,
        artists: ArtistProfileRegistry,
        artistsByGenre: Map<String, Set<ArtistProfile>>,
        a: String,
        b: String,
    ): Double {
        val left = artistsByGenre[a].orEmpty()
        val right = artistsByGenre[b].orEmpty()
        if (left.isEmpty() || right.isEmpty()) return graph.graphScore(a, b)
        return settings.graphWeight * graph.graphScore(a, b) +
            settings.cooccurrenceWeight * jaccard(left, right) +
            settings.networkWeight * network(artists, left, right)
    }

    private fun jaccard(a: Set<ArtistProfile>, b: Set<ArtistProfile>): Double =
        (a intersect b).size.toDouble() / (a union b).size

    private fun network(artists: ArtistProfileRegistry, a: Set<ArtistProfile>, b: Set<ArtistProfile>): Double {
        fun linkedCount(from: Set<ArtistProfile>, to: Set<ArtistProfile>) = from.count { p -> artists.linkedOf(p).any(to::contains) }
        return (linkedCount(a, b) + linkedCount(b, a)).toDouble() / (a.size + b.size)
    }

    private fun neighbors(ids: List<String>, row: DoubleArray, self: Int): List<String> = ids.indices
        .filter { it != self && row[it] > 0.0 }
        .sortedWith(compareByDescending<Int> { row[it] }.thenBy { ids[it] })
        .take(settings.maxNeighbors)
        .map { ids[it] }

    private fun normalize(points: List<Pair<Double, Double>>): List<Pair<Double, Double>> {
        val scale = points.maxOfOrNull { maxOf(abs(it.first), abs(it.second)) } ?: return points
        if (scale == 0.0) return points.map { 0.0 to 0.0 }
        return points.map { it.first / scale to it.second / scale }
    }
}
