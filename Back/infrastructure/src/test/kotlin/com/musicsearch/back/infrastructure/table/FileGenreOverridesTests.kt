package com.musicsearch.back.infrastructure.table

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertTrue

class FileGenreOverridesTests {

    @Test
    fun `표기가 달라도 같은 곡이면 지정 장르를 준다`() {
        val overrides = FileGenreOverrides(TrackGenresTable(mapOf("Get Lucky (feat. Pharrell)|DAFT PUNK" to listOf(" Disco ", "Funk"))))

        assertEquals(setOf("disco", "funk"), overrides.genresOf("get lucky", "Daft Punk"))
        assertTrue(overrides.genresOf("One More Time", "Daft Punk").isEmpty())
        assertEquals(listOf("Get Lucky (feat. Pharrell)" to "DAFT PUNK"), overrides.all().map { it.title to it.artist })
    }

    @Test
    fun `키에 세로선이 없거나 장르가 비면 로드에 실패한다`() {
        assertFailsWith<IllegalStateException> { FileGenreOverrides(TrackGenresTable(mapOf("Get Lucky" to listOf("disco")))) }
        assertFailsWith<IllegalStateException> { FileGenreOverrides(TrackGenresTable(mapOf("Get Lucky|Daft Punk" to listOf(" ")))) }
    }
}
