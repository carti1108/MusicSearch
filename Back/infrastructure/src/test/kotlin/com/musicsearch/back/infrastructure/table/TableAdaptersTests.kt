package com.musicsearch.back.infrastructure.table

import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import com.musicsearch.back.domain.recommendation.GenreGraph
import com.musicsearch.back.domain.recommendation.GenreNode
import org.junit.jupiter.api.io.TempDir
import java.nio.file.Files
import java.nio.file.Path
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull
import kotlin.test.assertTrue

class TableAdaptersTests {

    private val mapper = jacksonObjectMapper()
    private val fixtures = "classpath:recommendation-fixtures"

    private val taxonomyTable = TableFiles.read("$fixtures/genre-taxonomy.json", GenreTaxonomyTable::class.java, mapper)

    @TempDir
    lateinit var dir: Path

    // --- 장르 분류 ---

    @Test
    fun `표에 있는 장르는 바로 대분류를 준다`() {
        val taxonomy = FileGenreTaxonomy(taxonomyTable)

        assertEquals("indie", taxonomy.categoryOf("shoegaze")) // 표의 키는 소문자로 맞춘다
        assertEquals("rock", taxonomy.categoryOf("rock"))
    }

    @Test
    fun `표에 없는 장르는 미분류다`() {
        assertNull(FileGenreTaxonomy(taxonomyTable).categoryOf("nu-gaze"))
    }

    @Test
    fun `대분류 목록에 없는 대분류로 매핑하면 로드에 실패한다`() {
        val broken = GenreTaxonomyTable(categories = listOf("indie"), genreToCategory = mapOf("rock" to "rock"))
        assertFailsWith<IllegalStateException> { FileGenreTaxonomy(broken) }
    }

    @Test
    fun `relations가 없는 기존 표도 그래프로 읽힌다`() {
        val graph = GenreTaxonomyTable(categories = listOf("rock"), genreToCategory = mapOf("Hard Rock" to "rock")).toGenreGraph()

        assertEquals(GenreNode("hard-rock", "hard rock", "rock"), graph.find("hard-rock"))
    }

    @Test
    fun `표를 장르 그래프로 바꾸면 id로 합치고 계보와 인접을 잇는다`() {
        val graph = taxonomyTable.toGenreGraph()

        assertEquals(listOf("house", "post-rock", "rock", "shoegaze"), graph.nodes.map { it.id }) // Post Rock과 post-rock은 한 노드
        val shoegaze = graph.find("shoegaze")!!
        assertEquals("indie", shoegaze.categoryId)
        assertEquals(setOf("rock"), shoegaze.parentIds)
        assertEquals(setOf("post-rock"), shoegaze.relatedIds)
        assertEquals(GenreGraph.DIRECT, graph.graphScore("post-rock", "shoegaze"))
    }

    @Test
    fun `relations에 사전에 없는 parentIds가 있으면 로드에 실패한다`() {
        val broken = GenreTaxonomyTable(
            categories = listOf("indie"),
            genreToCategory = mapOf("shoegaze" to "indie"),
            relations = mapOf("shoegaze" to GenreTaxonomyTable.Relation(parentIds = listOf("ghost genre"))),
        )
        val e = assertFailsWith<IllegalStateException> { broken.toGenreGraph() }
        assertTrue(e.message!!.contains("shoegaze → ghost-genre"))
    }

    @Test
    fun `relations의 키가 사전에 없거나 같은 id가 다른 대분류면 로드에 실패한다`() {
        assertFailsWith<IllegalStateException> {
            GenreTaxonomyTable(
                categories = listOf("indie"),
                genreToCategory = mapOf("shoegaze" to "indie"),
                relations = mapOf("ghost" to GenreTaxonomyTable.Relation(parentIds = listOf("shoegaze"))),
            ).toGenreGraph()
        }
        assertFailsWith<IllegalStateException> {
            GenreTaxonomyTable(categories = listOf("indie", "rock"), genreToCategory = mapOf("Post Rock" to "rock", "post-rock" to "indie"))
                .toGenreGraph()
        }
    }

    @Test
    fun `별칭이있을때_대분류를물으면_본래장르의대분류를주는지`() {
        // given
        val table = GenreTaxonomyTable(
            categories = listOf("electronic"),
            genreToCategory = mapOf("drum & bass" to "electronic"),
            aliases = mapOf("drum & bass" to listOf("Drum and Bass")),
        )

        // when
        val category = FileGenreTaxonomy(table).categoryOf("drum and bass")

        // then
        assertEquals("electronic", category)
    }

    @Test
    fun `허용되지않은출처가있을때_읽으면_실패하는지`() {
        // given
        val table = GenreTaxonomyTable(categories = listOf("rock"), genreToCategory = mapOf("rock" to "rock"), sources = mapOf("rock" to "discogs"))

        // when / then
        assertFailsWith<IllegalStateException> { table.toGenreGraph() }
    }

    @Test
    fun `별칭이다른장르id와겹칠때_읽으면_실패하는지`() {
        // given
        val table = GenreTaxonomyTable(
            categories = listOf("rock"),
            genreToCategory = mapOf("rock" to "rock", "hard rock" to "rock"),
            aliases = mapOf("rock" to listOf("Hard Rock")),
        )

        // when / then
        assertFailsWith<IllegalStateException> { table.toGenreGraph() }
    }

    // --- 파일 읽기 ---

    @Test
    fun `파일 경로로도 읽는다`() {
        val file = dir.resolve("taxonomy.json")
        Files.writeString(file, """{"categories": ["pop"], "genreToCategory": {}}""")

        assertEquals(listOf("pop"), TableFiles.read(file.toString(), GenreTaxonomyTable::class.java, mapper).categories)
    }

    @Test
    fun `모르는 키가 있으면 오타로 보고 실패한다`() {
        val file = dir.resolve("typo.json")
        Files.writeString(file, """{"categories": ["pop"], "genreToCategroy": {"k-pop": "pop"}}""")

        assertFailsWith<IllegalStateException> { TableFiles.read(file.toString(), GenreTaxonomyTable::class.java, mapper) }
    }

    @Test
    fun `없거나 형식이 틀린 파일은 위치를 담아 실패한다`() {
        val missing = assertFailsWith<IllegalStateException> {
            TableFiles.read("classpath:nope.json", GenreTaxonomyTable::class.java, mapper)
        }
        assertTrue("classpath:nope.json" in missing.message.orEmpty())

        val file = dir.resolve("broken.json")
        Files.writeString(file, """{"categories": "pop"}""")
        assertFailsWith<IllegalStateException> { TableFiles.read(file.toString(), GenreTaxonomyTable::class.java, mapper) }
    }

    // --- 가수 사전 ---

    private fun seed(json: String) = mapper.readValue(json, SeedArtistsTable::class.java)

    @Test
    fun `가수 사전을 읽어 장르는 소문자로 맞추고 기본 스토어는 us다`() {
        val registry = seed(
            """{"artists": [
              {"name": "Mk.gee", "genres": ["Shoegaze"], "related": ["검정치마"]},
              {"name": "검정치마", "aliases": ["The Black Skirts"], "store": "jp"}
            ]}""",
        ).toRegistry(taxonomyTable)

        val mkgee = registry.findByArtist("Mk.gee")!!
        assertEquals(setOf("shoegaze"), mkgee.genres)
        assertEquals("us", mkgee.store)
        assertEquals("jp", registry.findByArtist("The Black Skirts")?.store)
    }

    @Test
    fun `장르 분류 표에 없는 장르가 있으면 실패한다`() {
        assertFailsWith<IllegalStateException> {
            seed("""{"artists": [{"name": "A", "genres": ["hyperpop"]}]}""").toRegistry(taxonomyTable)
        }
    }

    @Test
    fun `폐기된 vibes 키가 남아 있으면 오타처럼 로드에 실패한다`() {
        val file = dir.resolve("seed-artists.json")
        Files.writeString(file, """{"artists": [{"name": "A", "vibes": ["vibe:warm-analog"]}]}""")

        assertFailsWith<IllegalStateException> { TableFiles.read(file.toString(), SeedArtistsTable::class.java, mapper) }
    }
}
