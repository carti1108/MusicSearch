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

/**
 * 장르 그래프와 가수 사전으로 2D 장르 맵을 계산한다 (REC-001-B, MAP-001).
 *
 * 지도에 오르는 세부장르(활성 노드)는 가수 사전에서 가수가 1명 이상 쓰는 세부장르다.
 * - 그래프 점수: [GenreGraph.graphScore]
 * - 공출현 점수: 두 장르를 쓰는 가수 집합의 Jaccard
 * - 연결망 점수: 두 장르의 가수 중 상대 장르의 다른 가수와 `related`로 이어진 가수의 비율
 *
 * 거리 = 1 - 유사도로 [ClassicalMds]에 넣고, 좌표는 두 축 공통 최대 절댓값으로 나눠 -1~1에 맞춘다.
 */
class GenreMapCalculator(private val settings: GenreMapSettings = GenreMapSettings()) {

    fun calculate(graph: GenreGraph, artists: ArtistProfileRegistry): GenreMap {
        val artistsByGenre = artistsByGenre(graph, artists)
        val ids = artistsByGenre.keys.sorted()
        if (ids.isEmpty()) return GenreMap(emptyList())

        val similarity = Array(ids.size) { i ->
            DoubleArray(ids.size) { j -> if (i == j) 1.0 else similarity(graph, artists, artistsByGenre, ids[i], ids[j]) }
        }
        val coordinates = normalize(ClassicalMds.project(Array(ids.size) { i -> DoubleArray(ids.size) { j -> 1.0 - similarity[i][j] } }))
        val active = ids.toSet()

        return GenreMap(
            ids.mapIndexed { i, id ->
                val node = graph.find(id)!!
                GenreMapNode(
                    id = id,
                    displayName = node.displayName,
                    categoryId = node.categoryId,
                    x = coordinates[i].first,
                    y = coordinates[i].second,
                    parentIds = node.parentIds.filter(active::contains).sorted(),
                    neighborIds = neighbors(ids, similarity[i], i),
                )
            },
        )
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
        val left = artistsByGenre.getValue(a)
        val right = artistsByGenre.getValue(b)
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
        val scale = points.maxOf { maxOf(abs(it.first), abs(it.second)) }
        if (scale == 0.0) return points.map { 0.0 to 0.0 }
        return points.map { it.first / scale to it.second / scale }
    }
}
