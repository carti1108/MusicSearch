package com.musicsearch.back.domain.track

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

class MusicAppTests {

    @Test
    fun `요청 값이 없으면 Spotify다`() {
        assertEquals(MusicApp.SPOTIFY, MusicApp.of(null))
    }

    @Test
    fun `요청 값으로 앱을 찾고 모르는 값은 실패한다`() {
        assertEquals(MusicApp.APPLE_MUSIC, MusicApp.of("apple-music"))
        assertFailsWith<InvalidMusicAppException> { MusicApp.of("melon") }
        assertFailsWith<InvalidMusicAppException> { MusicApp.of("SPOTIFY") }
    }

    @Test
    fun `검색 링크는 제목과 가수를 퍼센트 인코딩하고 공백은 %20이다`() {
        assertEquals(
            "https://open.spotify.com/search/Rock%20%26%20Roll%20%EA%B2%80%EC%A0%95%EC%B9%98%EB%A7%88",
            TrackLinks.search(MusicApp.SPOTIFY, "Rock & Roll", "검정치마").url,
        )
        assertEquals(
            "https://music.apple.com/search?term=Creep%20Radiohead",
            TrackLinks.search(MusicApp.APPLE_MUSIC, "Creep", "Radiohead").url,
        )
        assertEquals(TrackLink.Kind.SEARCH, TrackLinks.search(MusicApp.SPOTIFY, "a", "b").kind)
    }
}
