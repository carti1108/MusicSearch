package com.musicsearch.back.infrastructure.taxonomy

import com.musicsearch.back.infrastructure.table.GenreTaxonomyTable
import com.musicsearch.back.infrastructure.table.GenreTaxonomyTable.Relation
import com.musicsearch.back.infrastructure.taxonomy.WikidataGenreLink.Kind
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull
import kotlin.test.assertFailsWith
import kotlin.test.assertTrue

class GenreTaxonomyMergerTests {

    private val categories = listOf("rock", "electronic", "indie")

    private fun legacy(vararg genres: Pair<String, String>, relations: Map<String, Relation> = emptyMap()) =
        GenreTaxonomyTable(categories = categories, genreToCategory = genres.toMap(), relations = relations)

    private fun sources(
        legacy: GenreTaxonomyTable,
        musicBrainz: List<MusicBrainzGenre> = emptyList(),
        wikidata: List<WikidataGenreLink> = emptyList(),
        overrides: GenreTaxonomyOverrides = GenreTaxonomyOverrides(),
        musicBrainzRelations: List<MusicBrainzGenreRelation> = emptyList(),
        wikipedia: List<WikipediaGenreLinks> = emptyList(),
    ) = GenreTaxonomySources(legacy, musicBrainz, wikidata, overrides, musicBrainzRelations, wikipedia)

    @Test
    fun `기존장르와MusicBrainz장르가있을때_병합하면_둘다사전에남고출처가붙는지`() {
        // given
        val input = sources(
            legacy = legacy("rock" to "rock"),
            musicBrainz = listOf(MusicBrainzGenre("mb-rock", "rock"), MusicBrainzGenre("mb-krautrock", "krautrock")),
            wikidata = listOf(WikidataGenreLink("mb-krautrock", "mb-rock", Kind.PARENT)),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals(mapOf("krautrock" to "rock", "rock" to "rock"), merged.table.genreToCategory)
        assertEquals(mapOf("krautrock" to "wikidata", "rock" to "legacy"), merged.table.sources)
        assertEquals(1, merged.report.legacyMatchedMusicBrainz)
    }

    @Test
    fun `철자만다른MusicBrainz장르가있을때_병합하면_기존이름에별칭으로붙는지`() {
        // given
        val input = sources(
            legacy = legacy("drum & bass" to "electronic"),
            musicBrainz = listOf(MusicBrainzGenre("mb-dnb", "drum and bass")),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals(mapOf("drum & bass" to "electronic"), merged.table.genreToCategory)
        assertEquals(mapOf("drum & bass" to listOf("drum and bass")), merged.table.aliases)
    }

    @Test
    fun `Wikidata상위관계가있을때_병합하면_상위장르로잇고대분류를물려받는지`() {
        // given
        val input = sources(
            legacy = legacy("rock" to "rock"),
            musicBrainz = listOf(
                MusicBrainzGenre("mb-rock", "rock"),
                MusicBrainzGenre("mb-pr", "post-rock"),
                MusicBrainzGenre("mb-mr", "math rock"),
            ),
            wikidata = listOf(
                WikidataGenreLink("mb-pr", "mb-rock", Kind.PARENT),
                WikidataGenreLink("mb-mr", "mb-pr", Kind.PARENT),
            ),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals(listOf("post-rock"), merged.table.relations.getValue("math rock").parentIds)
        assertEquals("rock", merged.table.genreToCategory["math rock"])
    }

    @Test
    fun `먼조상까지상위장르로받았을때_병합하면_가장가까운상위장르만남기는지`() {
        // given
        val input = sources(
            legacy = legacy("electronic" to "electronic"),
            musicBrainz = listOf(
                MusicBrainzGenre("mb-e", "electronic"),
                MusicBrainzGenre("mb-ee", "experimental electronic"),
                MusicBrainzGenre("mb-dc", "deconstructed club"),
            ),
            wikidata = listOf(
                WikidataGenreLink("mb-ee", "mb-e", Kind.PARENT),
                WikidataGenreLink("mb-dc", "mb-ee", Kind.PARENT),
                WikidataGenreLink("mb-dc", "mb-e", Kind.PARENT),
            ),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals(listOf("experimental electronic"), merged.table.relations.getValue("deconstructed club").parentIds)
    }

    @Test
    fun `MusicBrainz하위장르와융합관계가있을때_병합하면_상위장르로잇고Wikidata상위장르는쓰지않는지`() {
        // given
        val input = sources(
            legacy = legacy("rock" to "rock", "metal" to "rock"),
            musicBrainz = listOf(
                MusicBrainzGenre("mb-rock", "rock"),
                MusicBrainzGenre("mb-metal", "metal"),
                MusicBrainzGenre("mb-sg", "shoegaze"),
                MusicBrainzGenre("mb-bg", "blackgaze"),
            ),
            wikidata = listOf(WikidataGenreLink("mb-sg", "mb-metal", Kind.PARENT)),
            musicBrainzRelations = listOf(
                MusicBrainzGenreRelation("mb-rock", "mb-sg", "subgenre", "subgenres"),
                MusicBrainzGenreRelation("mb-bg", "mb-metal", "fusion of", "fusion of"),
                MusicBrainzGenreRelation("mb-bg", "mb-sg", "fusion of", "fusion of"),
            ),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals(listOf("rock"), merged.table.relations.getValue("shoegaze").parentIds)
        assertEquals(listOf("metal", "shoegaze"), merged.table.relations.getValue("blackgaze").parentIds)
        assertEquals("musicbrainz", merged.table.sources["shoegaze"])
    }

    @Test
    fun `MusicBrainz영향관계가있을때_병합하면_관련장르로잇는지`() {
        // given
        val input = sources(
            legacy = legacy("rock" to "rock", "shoegaze" to "rock"),
            musicBrainz = listOf(MusicBrainzGenre("mb-rock", "rock"), MusicBrainzGenre("mb-sg", "shoegaze")),
            musicBrainzRelations = listOf(MusicBrainzGenreRelation("mb-sg", "mb-rock", "influenced by", "influenced by")),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals(Relation(parentIds = emptyList(), relatedIds = listOf("rock")), merged.table.relations["shoegaze"])
    }

    @Test
    fun `Wikipedia뿌리와하위장르가있을때_병합하면_둘다상위장르로잇는지`() {
        // given
        val input = sources(
            legacy = legacy("electronic" to "electronic"),
            musicBrainz = listOf(
                MusicBrainzGenre("mb-e", "electronic"),
                MusicBrainzGenre("mb-jc", "jersey club"),
                MusicBrainzGenre("mb-dc", "deconstructed club"),
                MusicBrainzGenre("mb-bb", "bubblegum bass"),
            ),
            wikipedia = listOf(
                WikipediaGenreLinks("mb-dc", origins = listOf("mb-jc"), subgenres = listOf("mb-bb")),
                WikipediaGenreLinks("mb-jc", subgenres = emptyList(), origins = listOf("mb-e")),
            ),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals(listOf("jersey club"), merged.table.relations.getValue("deconstructed club").parentIds)
        assertEquals(listOf("deconstructed club"), merged.table.relations.getValue("bubblegum bass").parentIds)
        assertEquals("wikipedia", merged.table.sources["deconstructed club"])
    }

    @Test
    fun `속한장르와뿌리장르의대분류가다를때_병합하면_속한장르의대분류를쓰는지`() {
        // given
        val input = sources(
            legacy = GenreTaxonomyTable(
                categories = listOf("dance", "hiphop"),
                genreToCategory = mapOf("edm" to "dance", "grime" to "hiphop", "trap" to "hiphop"),
            ),
            musicBrainz = listOf(
                MusicBrainzGenre("mb-edm", "edm"),
                MusicBrainzGenre("mb-grime", "grime"),
                MusicBrainzGenre("mb-trap", "trap"),
                MusicBrainzGenre("mb-dc", "deconstructed club"),
            ),
            musicBrainzRelations = listOf(MusicBrainzGenreRelation("mb-edm", "mb-dc", "subgenre", "subgenres")),
            wikipedia = listOf(WikipediaGenreLinks("mb-dc", origins = listOf("mb-grime", "mb-trap"))),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals(listOf("edm", "grime", "trap"), merged.table.relations.getValue("deconstructed club").parentIds)
        assertEquals("dance", merged.table.genreToCategory["deconstructed club"])
    }

    @Test
    fun `속한장르가없을때_병합하면_뿌리장르로대분류를정하는지`() {
        // given
        val input = sources(
            legacy = GenreTaxonomyTable(categories = listOf("dance", "hiphop"), genreToCategory = mapOf("trap" to "hiphop")),
            musicBrainz = listOf(MusicBrainzGenre("mb-trap", "trap"), MusicBrainzGenre("mb-drill", "drill")),
            wikipedia = listOf(WikipediaGenreLinks("mb-drill", origins = listOf("mb-trap"))),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals("hiphop", merged.table.genreToCategory["drill"])
    }

    @Test
    fun `Wikipedia융합칸에장르가있을때_병합하면_상위가아니라관련장르로잇는지`() {
        // given
        val input = sources(
            legacy = legacy("hiphop" to "hiphop"),
            musicBrainz = listOf(MusicBrainzGenre("mb-hh", "hiphop"), MusicBrainzGenre("mb-drill", "drill"), MusicBrainzGenre("mb-jc", "jersey club")),
            wikipedia = listOf(
                WikipediaGenreLinks("mb-drill", origins = listOf("mb-hh"), fusions = listOf("mb-jc")),
                WikipediaGenreLinks("mb-jc", origins = listOf("mb-hh")),
            ),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals(listOf("hiphop"), merged.table.relations.getValue("jersey club").parentIds)
        assertEquals(listOf("jersey club"), merged.table.relations.getValue("drill").relatedIds)
    }

    @Test
    fun `Wikipedia파생칸에만적힌장르일때_병합하면_뿌리로잇되대분류는속한장르를따르는지`() {
        // given
        val input = sources(
            legacy = GenreTaxonomyTable(
                categories = listOf("dance", "hiphop"),
                genreToCategory = mapOf("edm" to "dance", "grime" to "hiphop", "trap" to "hiphop"),
            ),
            musicBrainz = listOf(
                MusicBrainzGenre("mb-edm", "edm"),
                MusicBrainzGenre("mb-grime", "grime"),
                MusicBrainzGenre("mb-trap", "trap"),
                MusicBrainzGenre("mb-dc", "deconstructed club"),
            ),
            musicBrainzRelations = listOf(MusicBrainzGenreRelation("mb-edm", "mb-dc", "subgenre", "subgenres")),
            wikipedia = listOf(
                WikipediaGenreLinks("mb-grime", derivatives = listOf("mb-dc")),
                WikipediaGenreLinks("mb-trap", derivatives = listOf("mb-dc")),
            ),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals(listOf("edm", "grime", "trap"), merged.table.relations.getValue("deconstructed club").parentIds)
        assertEquals("dance", merged.table.genreToCategory["deconstructed club"])
    }

    @Test
    fun `Wikipedia뿌리가다른뿌리의조상일때_병합하면_먼조상정리로지우지않는지`() {
        // given
        val input = sources(
            legacy = legacy("house" to "dance"),
            musicBrainz = listOf(MusicBrainzGenre("mb-h", "house"), MusicBrainzGenre("mb-ah", "acid house"), MusicBrainzGenre("mb-t", "techno")),
            wikipedia = listOf(
                WikipediaGenreLinks("mb-t", origins = listOf("mb-h", "mb-ah")),
                WikipediaGenreLinks("mb-ah", origins = listOf("mb-h")),
            ),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals(listOf("house", "acid house"), merged.table.relations.getValue("techno").parentIds)
    }

    @Test
    fun `영향관계가있을때_병합하면_관련장르로잇는지`() {
        // given
        val input = sources(
            legacy = legacy("rock" to "rock", "krautrock" to "rock"),
            musicBrainz = listOf(MusicBrainzGenre("mb-rock", "rock"), MusicBrainzGenre("mb-kr", "krautrock")),
            wikidata = listOf(WikidataGenreLink("mb-kr", "mb-rock", Kind.INFLUENCE)),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals(Relation(parentIds = emptyList(), relatedIds = listOf("rock")), merged.table.relations["krautrock"])
    }

    @Test
    fun `순환이생기는상위관계가있을때_병합하면_그연결을버리고리포트에남기는지`() {
        // given
        val input = sources(
            legacy = legacy("a" to "rock", "b" to "rock", relations = mapOf("b" to Relation(parentIds = listOf("a")))),
            musicBrainz = listOf(MusicBrainzGenre("mb-a", "a"), MusicBrainzGenre("mb-b", "b")),
            wikidata = listOf(WikidataGenreLink("mb-a", "mb-b", Kind.PARENT)),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals(listOf("a"), merged.table.relations.getValue("b").parentIds)
        assertEquals(null, merged.table.relations["a"])
        assertEquals(listOf("a → b"), merged.report.droppedCycleLinks)
    }

    @Test
    fun `대분류를정할수없는장르가있을때_병합하면_사전에서빼고미배정으로리포트하는지`() {
        // given
        val input = sources(
            legacy = legacy("rock" to "rock"),
            musicBrainz = listOf(MusicBrainzGenre("mb-x", "gagaku")),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals(setOf("rock"), merged.table.genreToCategory.keys)
        assertEquals(listOf("gagaku"), merged.report.uncategorized)
    }

    @Test
    fun `보정파일에대분류가있을때_병합하면_보정값이우선하고출처가ai인지`() {
        // given
        val input = sources(
            legacy = legacy("rock" to "rock"),
            musicBrainz = listOf(MusicBrainzGenre("mb-x", "gagaku")),
            overrides = GenreTaxonomyOverrides(
                mapOf("gagaku" to GenreTaxonomyOverrides.Override(category = "indie", related = listOf("rock"))),
            ),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals("indie", merged.table.genreToCategory["gagaku"])
        assertEquals("ai", merged.table.sources["gagaku"])
        assertEquals(listOf("rock"), merged.table.relations.getValue("gagaku").relatedIds)
        assertTrue(merged.report.uncategorized.isEmpty())
    }

    @Test
    fun `보정파일에새대분류가있을때_병합하면_대분류목록에더하고장르에쓸수있는지`() {
        // given
        val input = sources(
            legacy = legacy("pop" to "pop"),
            musicBrainz = listOf(MusicBrainzGenre("mb-p", "pop"), MusicBrainzGenre("mb-g", "griot")),
            overrides = GenreTaxonomyOverrides(
                categories = listOf("world"),
                genres = mapOf("griot" to GenreTaxonomyOverrides.Override(category = "world")),
            ),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals("world", merged.table.categories.last())
        assertEquals("world", merged.table.genreToCategory["griot"])
    }

    @Test
    fun `보정파일에합칠대분류가있을때_병합하면_대분류목록에서빼고기존배정을대상대분류로바꾸는지`() {
        // given
        val input = sources(
            legacy = GenreTaxonomyTable(
                categories = listOf("pop", "jpop", "rock"),
                genreToCategory = mapOf("pop" to "pop", "j-pop" to "jpop", "j-rock" to "jpop", "rock" to "rock"),
            ),
            overrides = GenreTaxonomyOverrides(
                mergedCategories = mapOf("jpop" to "pop"),
                genres = mapOf("j-rock" to GenreTaxonomyOverrides.Override(category = "rock")),
            ),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertEquals(listOf("pop", "rock"), merged.table.categories)
        assertEquals(mapOf("j-pop" to "pop", "j-rock" to "rock", "pop" to "pop", "rock" to "rock"), merged.table.genreToCategory)
    }

    @Test
    fun `보정파일의합칠대분류가기존대분류가아닐때_병합하면_실패하는지`() {
        // given
        val input = sources(
            legacy = legacy("rock" to "rock"),
            overrides = GenreTaxonomyOverrides(mergedCategories = mapOf("kpop" to "rock")),
        )

        // when / then
        assertFailsWith<IllegalStateException> { GenreTaxonomyMerger.merge(input) }
    }

    @Test
    fun `보정파일에뺄장르가있을때_병합하면_사전과연결에서빼고리포트에남기는지`() {
        // given
        val input = sources(
            legacy = legacy("pop" to "pop"),
            musicBrainz = listOf(MusicBrainzGenre("mb-p", "pop"), MusicBrainzGenre("mb-a", "asmr"), MusicBrainzGenre("mb-x", "whisper pop")),
            musicBrainzRelations = listOf(
                MusicBrainzGenreRelation("mb-a", "mb-x", "subgenre", "subgenres"),
                MusicBrainzGenreRelation("mb-p", "mb-x", "subgenre", "subgenres"),
            ),
            overrides = GenreTaxonomyOverrides(excluded = listOf("asmr")),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertNull(merged.table.genreToCategory["asmr"])
        assertEquals(listOf("pop"), merged.table.relations.getValue("whisper pop").parentIds)
        assertEquals(listOf("asmr"), merged.report.excluded)
    }

    @Test
    fun `보정파일의뺄장르가기존사전장르일때_병합하면_실패하는지`() {
        // given
        val input = sources(
            legacy = legacy("pop" to "pop"),
            musicBrainz = listOf(MusicBrainzGenre("mb-p", "pop")),
            overrides = GenreTaxonomyOverrides(excluded = listOf("pop")),
        )

        // when / then
        assertFailsWith<IllegalStateException> { GenreTaxonomyMerger.merge(input) }
    }

    @Test
    fun `보정파일에합칠기존장르가있을때_병합하면_대상장르의별칭이되고연결을넘기는지`() {
        // given
        val input = sources(
            legacy = legacy(
                "rock" to "rock", "hip-hop/rap" to "rock",
                relations = mapOf("hip-hop/rap" to Relation(parentIds = listOf("rock"))),
            ),
            musicBrainz = listOf(MusicBrainzGenre("mb-r", "rock"), MusicBrainzGenre("mb-h", "hip hop")),
            overrides = GenreTaxonomyOverrides(merged = mapOf("hip-hop/rap" to "hip hop")),
        )

        // when
        val merged = GenreTaxonomyMerger.merge(input)

        // then
        assertNull(merged.table.genreToCategory["hip-hop/rap"])
        assertEquals(listOf("hip-hop/rap"), merged.table.aliases["hip hop"])
        assertEquals(listOf("rock"), merged.table.relations.getValue("hip hop").parentIds)
        assertEquals(mapOf("hip-hop/rap" to "hip hop"), merged.report.merged)
    }

    @Test
    fun `보정파일의합칠장르가기존사전장르가아닐때_병합하면_실패하는지`() {
        // given
        val input = sources(
            legacy = legacy("rock" to "rock"),
            musicBrainz = listOf(MusicBrainzGenre("mb-r", "rock"), MusicBrainzGenre("mb-k", "krautrock")),
            overrides = GenreTaxonomyOverrides(merged = mapOf("krautrock" to "rock")),
        )

        // when / then
        assertFailsWith<IllegalStateException> { GenreTaxonomyMerger.merge(input) }
    }

    @Test
    fun `보정파일의합칠대상이사전에없을때_병합하면_실패하는지`() {
        // given
        val input = sources(
            legacy = legacy("rock" to "rock", "prog rock" to "rock"),
            overrides = GenreTaxonomyOverrides(merged = mapOf("prog rock" to "progressive rock")),
        )

        // when / then
        assertFailsWith<IllegalStateException> { GenreTaxonomyMerger.merge(input) }
    }

    @Test
    fun `보정파일에사전에없는장르가있을때_병합하면_실패하는지`() {
        // given
        val input = sources(
            legacy = legacy("rock" to "rock"),
            overrides = GenreTaxonomyOverrides(mapOf("nu-gaze" to GenreTaxonomyOverrides.Override(category = "indie"))),
        )

        // when / then
        assertFailsWith<IllegalStateException> { GenreTaxonomyMerger.merge(input) }
    }

    @Test
    fun `보정파일에없는대분류가있을때_병합하면_실패하는지`() {
        // given
        val input = sources(
            legacy = legacy("rock" to "rock"),
            overrides = GenreTaxonomyOverrides(mapOf("rock" to GenreTaxonomyOverrides.Override(category = "polka"))),
        )

        // when / then
        assertFailsWith<IllegalStateException> { GenreTaxonomyMerger.merge(input) }
    }
}
