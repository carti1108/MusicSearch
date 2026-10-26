package com.musicsearch.back.domain.catalog

/**
 * 원본 트랙 목록에 섞인 "곡이 아닌 제목"을 가린다 (REC-001 3절).
 * 원본(Discogs 등)이 헤딩을 일반 트랙처럼 적은 경우와, 추천할 의미가 없는 짧은 연결 트랙이다.
 */
object TrackTitleRules {
    private val PATTERNS = listOf(
        // 보너스 묶음: Bonus Tracks, CD Bonus Track, Japan Bonus Tracks
        Regex("""^((cd|japan(ese)?|digital|vinyl)\s+)?bonus\s+tracks?$"""),
        // 디스크 머리: Disc 1, CD 2, DVD 1: Live, Disc 1「Prema」 (Disco 2000, CDs And Vinyl은 아님)
        Regex("""^(disc|cd|dvd)\s*\d+\b.*$"""),
        // 면 머리: Side A
        Regex("""^side\s+[a-h]$"""),
        // 제목이 이것뿐인 연결 트랙 (Intro (Shoot The Breeze) 같은 곡은 남긴다)
        Regex("""^(intro|outro|interlude|skit)$"""),
    )

    fun isNotSong(title: String): Boolean {
        val normalized = title.trim().lowercase()
        return PATTERNS.any { it.matches(normalized) }
    }
}
