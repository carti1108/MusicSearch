package com.musicsearch.back.domain.recommendation

/** 두 장르 벡터 → 0~1 유사도 (REC-001-E). 2단계에서 임베딩 기반 soft cosine 구현체로 바꿀 자리 */
fun interface GenreSimilarity {
    fun similarity(a: SparseVector, b: SparseVector): Double
}

/** 1단계: 대분류 칸(0.5)이 포함된 장르 벡터의 단순 코사인. 같은 대분류면 부분 유사가 된다 */
object CosineGenreSimilarity : GenreSimilarity {
    override fun similarity(a: SparseVector, b: SparseVector): Double = a.cosine(b)
}
