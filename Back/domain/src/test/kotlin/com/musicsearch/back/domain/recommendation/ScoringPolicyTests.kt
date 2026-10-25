package com.musicsearch.back.domain.recommendation

import kotlin.test.Test
import kotlin.test.assertEquals

class ScoringPolicyTests {

    @Test
    fun `인기도 1인 곡은 점수가 0점35만큼 깎인다`() =
        assertEquals(0.65, NoveltyDecayScoring(0.35).score(1.0, 1.0), 1e-9)

    @Test
    fun `인기도 0인 곡은 유사도 그대로다`() =
        assertEquals(0.8, NoveltyDecayScoring(0.35).score(0.8, 0.0), 1e-9)
}
