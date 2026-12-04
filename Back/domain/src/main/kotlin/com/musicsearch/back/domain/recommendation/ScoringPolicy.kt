package com.musicsearch.back.domain.recommendation

/** 유사도와 인기도 → 최종 점수 (REC-001-B) */
fun interface ScoringPolicy {
    fun score(similarity: Double, popularity: Double): Double
}

/** `similarity × (1 − λ × popularity)`. 차트 상위곡만 나오지 않도록 인기도를 깎는다 */
class NoveltyDecayScoring(private val lambda: Double) : ScoringPolicy {
    override fun score(similarity: Double, popularity: Double): Double = similarity * (1 - lambda * popularity)
}
