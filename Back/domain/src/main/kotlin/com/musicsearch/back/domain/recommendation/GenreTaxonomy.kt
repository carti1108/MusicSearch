package com.musicsearch.back.domain.recommendation

/** 세부장르 → 대분류 (REC-001-A 2단 분류). 장르 이름은 소문자·앞뒤 공백 제거 상태로 들어온다. */
interface GenreTaxonomy {
    /** 대분류에 닿지 못하면 null (미분류) */
    fun categoryOf(genre: String): String?
}
