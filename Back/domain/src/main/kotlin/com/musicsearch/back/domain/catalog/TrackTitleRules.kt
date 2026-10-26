package com.musicsearch.back.domain.catalog

/**
 * 원본 트랙 목록에 섞인 "곡이 아닌 제목"을 가린다 (REC-001 선택 기준 ⑦).
 * 원본(Discogs 등)이 헤딩·부록을 일반 트랙처럼 적은 경우와, 추천할 의미가 없는 짧은 연결 트랙이다.
 * 라이브·데모·리믹스 같은 버전 표기는 여기서 거르지 않는다.
 */
object TrackTitleRules {
    private val PATTERNS = listOf(
        // 보너스 묶음·자리 표시: Bonus Tracks, CD Bonus Track, Bonus Track for Japan
        Regex(""".*\bbonus\s+tracks?\b.*"""),
        // 영상 부록: Fan meeting (Aug. 2010), Interview With …, Behind The Scenes, Audio Commentary
        Regex(""".*\b(fan\s*meeting|interview|behind\s+the\s+scenes|commentary)\b.*"""),
        // 메이킹 영상: Making Of The Album (The Making Of Love 같은 곡은 남긴다)
        Regex("""^making\s+of\b.*"""),
        // 디스크 머리: Disc 1, CD 2, DVD 1: Live, Disc 1「Prema」 (Disco 2000, CDs And Vinyl은 아님)
        Regex("""^(disc|cd|dvd)\s*\d+\b.*$"""),
        // 면 머리: Side A
        Regex("""^side\s+[a-h]$"""),
        // 제목이 이것뿐인 연결 트랙 (Intro (Shoot The Breeze) 같은 곡은 남긴다)
        Regex("""^(intro|outro|interlude|skit)$"""),
    )

    private val VERSION_TAIL = Regex("""\s*(\(.*|\[.*|\s-\s.*)$""")
    private val DEMO_TAIL = Regex(""".*(\(|\[|\s-\s)[^)\]]*\bdemo\b.*""")

    fun isNotSong(title: String): Boolean {
        val normalized = title.trim().lowercase()
        return PATTERNS.any { it.matches(normalized) }
    }

    /** 괄호·대괄호·` - ` 뒤에 버전 꼬리가 붙은 제목인지 (`Get Lucky (Live At …)`, `Song - Remastered`) */
    fun hasVersionTail(title: String): Boolean = VERSION_TAIL.containsMatchIn(title.trim())

    /** 데모 표시가 꼬리에 붙은 제목인지 (`Song (Demo)`, `Song - Demo Version`) */
    fun isDemo(title: String): Boolean = DEMO_TAIL.matches(title.trim().lowercase())
}
