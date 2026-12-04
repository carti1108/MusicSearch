package com.musicsearch.back.domain.track

import java.net.URLEncoder
import java.nio.charset.StandardCharsets

/**
 * 고른 앱에서 곡을 열 주소 (WTR-011).
 *
 * @property kind 곡 화면([Kind.TRACK]) 또는 곡을 못 찾았을 때의 검색 화면([Kind.SEARCH])
 */
data class TrackLink(val app: MusicApp, val url: String, val kind: Kind) {
    enum class Kind { TRACK, SEARCH }
}

/** 외부 호출 없이 문자열로 만드는 검색 링크 (WTR-011). 그래서 링크는 항상 붙는다 */
object TrackLinks {

    fun search(app: MusicApp, title: String, artist: String): TrackLink {
        val query = encode("$title $artist")
        val url = when (app) {
            MusicApp.SPOTIFY -> "https://open.spotify.com/search/$query"
            MusicApp.APPLE_MUSIC -> "https://music.apple.com/search?term=$query"
        }
        return TrackLink(app, url, TrackLink.Kind.SEARCH)
    }

    // 경로에도 쓰므로 공백은 +가 아니라 %20
    private fun encode(value: String): String = URLEncoder.encode(value, StandardCharsets.UTF_8).replace("+", "%20")
}
