package com.musicsearch.back.infrastructure.table

import com.musicsearch.back.domain.recommendation.GenreLayout
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith

class GenreLayoutTableTests {

    @Test
    fun `좌표표가있을때_도메인좌표로바꾸면_id별x와y가되는지`() {
        // given
        val table = GenreLayoutTable(mapOf("shoegaze" to listOf(0.5, -1.0)))

        // when
        val layout = table.toGenreLayout()

        // then
        assertEquals(GenreLayout(mapOf("shoegaze" to (0.5 to -1.0))), layout)
    }

    @Test
    fun `좌표가두개가아니거나범위를벗어날때_도메인좌표로바꾸면_실패하는지`() {
        // when / then
        assertFailsWith<IllegalStateException> { GenreLayoutTable(mapOf("a" to listOf(0.1))).toGenreLayout() }
        assertFailsWith<IllegalStateException> { GenreLayoutTable(mapOf("a" to listOf(0.1, 1.5))).toGenreLayout() }
    }

    @Test
    fun `도메인좌표가있을때_표로바꾸면_id순으로담기는지`() {
        // given
        val layout = GenreLayout(mapOf("b" to (0.1 to 0.2), "a" to (0.3 to 0.4)))

        // when
        val table = GenreLayoutTable.from(layout)

        // then
        assertEquals(listOf("a", "b"), table.coordinates.keys.toList())
        assertEquals(listOf(0.3, 0.4), table.coordinates.getValue("a"))
    }
}
