package com.musicsearch.back.domain.recommendation

import kotlin.math.ln
import kotlin.random.Random

data class Scored(val track: CatalogTrack, val score: Double)

/**
 * 점수 매긴 후보에서 결과 곡을 고른다 (REC-001-D).
 *
 * 1. 점수 0 초과, [select]의 exclude 아님 → 점수 내림차순으로 모으되 아티스트당 [RecommendationSettings.maxPerArtistInPool]곡까지,
 *    상위 [RecommendationSettings.candidatePoolSize]
 * 2. randomize면 점수 비례 비복원 가중 추출(Efraimidis–Spirakis, 언더플로를 피하려고 `ln(u) / score` 키), 아니면 점수순
 * 3. 그 순서로 훑으며 아티스트당 [RecommendationSettings.maxPerArtist]곡을 넘으면 건너뛰고 limit에서 멈춘다
 *
 * 후보가 모자라면 있는 만큼만 돌려준다. 0곡 처리는 호출하는 쪽이 한다.
 *
 * @param random 운영에서는 스레드 안전한 [Random.Default], 테스트에서는 시드 고정 Random
 */
class TrackSelector(
    private val settings: RecommendationSettings,
    private val random: Random,
) {
    fun select(candidates: List<Scored>, limit: Int, exclude: Set<String> = emptySet()): List<CatalogTrack> {
        val pool = topByScore(candidates.filter { it.score > 0.0 && it.track.id !in exclude })
        val ordered = if (settings.randomize) weightedShuffle(pool) else pool
        return pickWithArtistCap(ordered, limit)
    }

    // 카탈로그(수천~수만 곡)를 한 번 정렬해 점수순으로 훑는다. 아티스트 상한 때문에 힙만으로는 상위를 고를 수 없다
    private fun topByScore(candidates: List<Scored>): List<Scored> {
        val perArtist = mutableMapOf<String, Int>()
        val pool = mutableListOf<Scored>()
        for (candidate in candidates.sortedByDescending { it.score }) {
            if (pool.size >= settings.candidatePoolSize) break
            val count = perArtist.getOrDefault(candidate.track.artistKey, 0)
            if (count >= settings.maxPerArtistInPool) continue
            perArtist[candidate.track.artistKey] = count + 1
            pool += candidate
        }
        return pool
    }

    private fun weightedShuffle(pool: List<Scored>): List<Scored> =
        pool.map { it to ln(1.0 - random.nextDouble()) / it.score }
            .sortedByDescending { it.second }
            .map { it.first }

    private fun pickWithArtistCap(ordered: List<Scored>, limit: Int): List<CatalogTrack> {
        val perArtist = mutableMapOf<String, Int>()
        val picked = mutableListOf<CatalogTrack>()
        for (candidate in ordered) {
            if (picked.size >= limit) break
            val artistKey = candidate.track.artistKey
            val count = perArtist.getOrDefault(artistKey, 0)
            if (count >= settings.maxPerArtist) continue
            perArtist[artistKey] = count + 1
            picked += candidate.track
        }
        return picked
    }
}
