package com.musicsearch.back.domain.catalog

import org.junit.jupiter.params.ParameterizedTest
import org.junit.jupiter.params.provider.ValueSource
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class TrackTitleRulesTests {

    @ParameterizedTest(name = "{0}")
    @ValueSource(
        strings = [
            "Bonus Tracks", "Bonus Track", "CD Bonus Track", "Japan Bonus Tracks", "bonus tracks",
            "Disc 1", "Disc 1「Prema」", "CD 2", "DVD 1: Live", "Side A", "side b",
            "Intro", "Outro", "Interlude", "Skit", " intro ",
            "Fan meeting (Aug. 2010)", "Interview With IU", "Making Of The Album", "Behind The Scenes", "Audio Commentary",
            "Bonus Track for Japan", "Japanese Bonus Track",
        ],
    )
    fun `곡이 아닌 제목이다`(title: String) = assertTrue(TrackTitleRules.isNotSong(title))

    @ParameterizedTest(name = "{0}")
    @ValueSource(
        strings = [
            "Get Lucky", "Intro (Shoot The Breeze)", "Interlude: Shadows", "Side Effects", "Discovery",
            "CDs And Vinyl", "Bonus", "Outro (feat. X)", "Disco 2000", "밤편지",
            "Creep (Live)", "Live Forever", "The Making Of Love", "Demons", "Real Love (Demo)",
        ],
    )
    fun `실제 곡 제목이다`(title: String) = assertFalse(TrackTitleRules.isNotSong(title))
}
