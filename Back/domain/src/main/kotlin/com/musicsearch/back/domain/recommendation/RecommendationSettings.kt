package com.musicsearch.back.domain.recommendation

/**
 * 추천 수치 설정 (REC-001). 기본값이 정책 값이다.
 *
 * @property lambda 인기도 감쇄 (REC-001-B)
 * @property candidatePoolSize 가중 무작위 선택의 후보 수 (REC-001-D)
 * @property maxPerArtistInPool 후보를 모을 때 한 아티스트가 차지할 수 있는 최대 곡 수 (REC-001-D)
 * @property maxPerArtist 한 아티스트 최대 곡 수 (REC-001-D)
 * @property randomize false면 점수순 그대로 (테스트·디버그용)
 * @property subgenreWeight 장르 벡터의 세부장르 칸 값 (REC-001-A)
 * @property categoryWeight 장르 벡터의 대분류 칸 값 (REC-001-A)
 * @property moodWeightInSimilarity 디깅 유사도에서 무드 코사인의 비중 (REC-001-E)
 * @property relationWeightInSimilarity 디깅 유사도에서 가수 연결망 점수의 비중 (REC-001-E). 장르·결 비중은 1 − 무드 − 연결망
 */
data class RecommendationSettings(
    val lambda: Double = 0.35,
    val candidatePoolSize: Int = 100,
    val maxPerArtistInPool: Int = 5,
    val maxPerArtist: Int = 2,
    val randomize: Boolean = true,
    val subgenreWeight: Double = 1.0,
    val categoryWeight: Double = 0.5,
    val moodWeightInSimilarity: Double = 0.25,
    val relationWeightInSimilarity: Double = 0.20,
) {
    init {
        require(lambda in 0.0..1.0) { "lambda는 0~1: $lambda" }
        require(candidatePoolSize > 0) { "candidatePoolSize는 1 이상: $candidatePoolSize" }
        require(maxPerArtist > 0) { "maxPerArtist는 1 이상: $maxPerArtist" }
        require(maxPerArtistInPool >= maxPerArtist) { "maxPerArtistInPool은 maxPerArtist 이상: $maxPerArtistInPool" }
        require(subgenreWeight > 0.0 && categoryWeight >= 0.0) { "장르 칸 가중치는 양수" }
        require(moodWeightInSimilarity >= 0.0 && relationWeightInSimilarity >= 0.0) { "디깅 비중은 0 이상" }
        require(moodWeightInSimilarity + relationWeightInSimilarity <= 1.0) {
            "무드·연결망 비중의 합은 1 이하: $moodWeightInSimilarity + $relationWeightInSimilarity"
        }
    }
}
