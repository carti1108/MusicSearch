package com.musicsearch.back.domain.recommendation

import kotlin.test.Test
import kotlin.test.assertEquals

class TrackKeyTests {

    @Test
    fun `feat 괄호 리마스터 표기와 대소문자 공백을 무시한다`() {
        val expected = TrackKey.of("Get Lucky", "Daft Punk")
        assertEquals(expected, TrackKey.of("Get Lucky (feat. Pharrell Williams)", "Daft Punk"))
        assertEquals(expected, TrackKey.of("Get Lucky - Remastered 2013", " DAFT  PUNK "))
        assertEquals(expected, TrackKey.of("Get Lucky [Radio Edit]", "daft punk"))
    }

    @Test
    fun `키는 곡명과 아티스트를 세로선으로 잇는다`() =
        assertEquals("get lucky|daft punk", TrackKey.of("Get Lucky!", "Daft Punk"))

    @Test
    fun `한글은 그대로 두고 공백만 정리한다`() =
        assertEquals(TrackKey.of("밤편지", "아이유"), TrackKey.of(" 밤편지 ", "아이유"))

    @Test
    fun `일본어 등 다른 언어 문자도 키에 남는다`() =
        assertEquals("夜に駆ける|yoasobi", TrackKey.of("夜に駆ける", "YOASOBI"))

    @Test
    fun `아티스트의 feat 표기도 제거한다`() {
        assertEquals(TrackKey.ofArtist("Daft Punk"), TrackKey.ofArtist("Daft Punk feat. Pharrell Williams"))
        assertEquals(TrackKey.ofArtist("Daft Punk"), TrackKey.ofArtist("Daft Punk ft. Pharrell"))
    }
}
