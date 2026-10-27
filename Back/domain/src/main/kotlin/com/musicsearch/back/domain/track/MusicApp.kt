package com.musicsearch.back.domain.track

/**
 * 곡을 열 음악 앱 (SET-002). 앱을 늘릴 때는 항목과 검색 링크([TrackLinks])를 추가한다.
 *
 * @property apiValue 요청 파라미터 `app`과 응답에 쓰는 값
 */
enum class MusicApp(val apiValue: String) {
    SPOTIFY("spotify"),
    APPLE_MUSIC("apple-music"),
    ;

    companion object {
        val DEFAULT = SPOTIFY

        /**
         * 요청 값을 앱으로 바꾼다. 없으면 [DEFAULT].
         * @throws InvalidMusicAppException 목록에 없는 값
         */
        fun of(value: String?): MusicApp {
            if (value == null) return DEFAULT
            return entries.firstOrNull { it.apiValue == value } ?: throw InvalidMusicAppException()
        }
    }
}

/** 요청의 `app`이 목록에 없는 값 (SET-002, API는 INVALID_REQUEST) */
class InvalidMusicAppException : RuntimeException("알 수 없는 음악 앱")
