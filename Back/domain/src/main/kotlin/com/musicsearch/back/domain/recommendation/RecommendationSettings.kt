package com.musicsearch.back.domain.recommendation

/**
 * 추천 수치 설정 (REC-001). 기본값이 정책 값이다.
 *
 * @property lambda 인기도 감쇄 (REC-001-B)
 * @property candidatePoolSize 가중 무작위 선택의 후보 수 (REC-001-D)
 * @property maxPerArtist 한 아티스트 최대 곡 수 (REC-001-D)
 * @property randomize false면 점수순 그대로 (테스트·디버그용)
 * @property subgenreWeight 장르 벡터의 세부장르 칸 값 (REC-001-A)
 * @property categoryWeight 장르 벡터의 대분류 칸 값 (REC-001-A)
 * @property moodWeightInSimilarity 디깅 유사도에서 무드 코사인의 비중 (REC-001-E)
 */
data class RecommendationSettings(
    val lambda: Double = 0.35,
    val candidatePoolSize: Int = 100,
    val maxPerArtist: Int = 2,
    val randomize: Boolean = true,
    val subgenreWeight: Double = 1.0,
    val categoryWeight: Double = 0.5,
    val moodWeightInSimilarity: Double = 0.3,
)
