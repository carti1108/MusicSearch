    package com.musicsearch.back.domain.recommendation

/** 대분류 × 무드 표와 세부장르 예외 표 (REC-001-A). 장르 이름은 소문자·앞뒤 공백 제거 상태로 들어온다. */
interface GenreMoodTable {
    /** 표에 없는 대분류면 빈 벡터 */
    fun moodOfCategory(category: String): SparseVector

    /** 무드가 이름에 드러나는 세부장르(dream pop, lo-fi 등)만 값이 있고, 나머지는 null */
    fun moodOverride(genre: String): SparseVector?
}
