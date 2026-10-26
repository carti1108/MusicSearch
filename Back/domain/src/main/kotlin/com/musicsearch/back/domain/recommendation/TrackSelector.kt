package com.musicsearch.back.domain.recommendation

import java.util.PriorityQueue
import kotlin.math.ln
import kotlin.random.Random

data class Scored(val track: CatalogTrack, val score: Double)

/**
 * 점수 매긴 후보에서 결과 곡을 고른다 (REC-001-D).
 *
 * 1. 점수 0 초과, [select]의 exclude 아님 → 점수 내림차순 상위 [RecommendationSettings.candidatePoolSize]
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
        val pool = topByScore(candidates.filter { it.score > 0.0 && it.track.id !in exclude }, settings.candidatePoolSize)
        val ordered = if (settings.randomize) weightedShuffle(pool) else pool
        return pickWithArtistCap(ordered, limit)
    }

    // 카탈로그 전체(약 5만 곡)를 정렬하지 않고 크기 [size]의 최소 힙으로 상위만 남긴다 (REC-001 응답 50ms 목표)
    private fun topByScore(candidates: List<Scored>, size: Int): List<Scored> {
        val heap = PriorityQueue<Scored>(size + 1, compareBy { it.score })
        for (candidate in candidates) {
            heap.add(candidate)
            if (heap.size > size) heap.poll()
        }
        return heap.sortedByDescending { it.score }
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
