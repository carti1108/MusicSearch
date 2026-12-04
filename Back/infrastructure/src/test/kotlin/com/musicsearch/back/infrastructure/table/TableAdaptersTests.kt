package com.musicsearch.back.infrastructure.table

import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import com.musicsearch.back.domain.recommendation.GenreGraph
import com.musicsearch.back.domain.recommendation.GenreNode
import com.musicsearch.back.domain.weather.Weather
import com.musicsearch.back.domain.weather.WeatherCondition
import org.junit.jupiter.api.io.TempDir
import java.nio.file.Files
import java.nio.file.Path
import java.time.LocalTime
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertNull
import kotlin.test.assertTrue

class TableAdaptersTests {

    private val mapper = jacksonObjectMapper()
    private val fixtures = "classpath:recommendation-fixtures"

    private val taxonomyTable = TableFiles.read("$fixtures/genre-taxonomy.json", GenreTaxonomyTable::class.java, mapper)
    private val moodTable = TableFiles.read("$fixtures/genre-mood.json", GenreMoodTableFile::class.java, mapper)
    private val weatherTable = TableFiles.read("$fixtures/weather-mood.json", WeatherMoodTable::class.java, mapper)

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

    // --- 무드 표 ---

    @Test
    fun `대분류 무드와 세부장르 예외를 준다`() {
        val table = FileGenreMoodTable(moodTable, taxonomyTable.categories.toSet())

        assertEquals(mapOf("calm" to 0.6, "bright" to 0.4), table.moodOfCategory("indie").weights)
        assertTrue(table.moodOfCategory("electronic").isZero())
        assertEquals(mapOf("dreamy" to 1.0), table.moodOverride("dream pop")?.weights)
        assertNull(table.moodOverride("shoegaze"))
    }

    @Test
    fun `정의 안 된 무드 키가 있으면 로드에 실패한다`() {
        val broken = moodTable.copy(overrides = mapOf("lo-fi" to mapOf("sleepy" to 1.0)))
        val e = assertFailsWith<IllegalStateException> { FileGenreMoodTable(broken, setOf("indie", "rock")) }
        assertTrue("sleepy" in e.message.orEmpty())
    }

    @Test
    fun `대분류 목록에 없는 대분류의 무드가 있으면 로드에 실패한다`() {
        assertFailsWith<IllegalStateException> { FileGenreMoodTable(moodTable, setOf("indie")) }
    }

    // --- 날씨 규칙 ---

    private fun weather(condition: WeatherCondition, temperature: Double) =
        Weather(condition, temperature, "Seoul", "", "01d")

    @Test
    fun `비 22시 3도면 상태 기온 시간대 무드를 더한다`() {
        val mapper = RuleWeatherMoodMapper(weatherTable, moodTable.moods.toSet())

        val mood = mapper.moodOf(weather(WeatherCondition.RAIN, 3.0), LocalTime.of(22, 0))

        assertEquals(mapOf("calm" to 1.5, "dreamy" to 0.5), mood.weights)
    }

    @Test
    fun `기온 구간 경계는 below 미만 atLeast 이상이다`() {
        val mapper = RuleWeatherMoodMapper(weatherTable, moodTable.moods.toSet())
        val noon = LocalTime.of(12, 0)

        assertEquals(mapOf("bright" to 1.0), mapper.moodOf(weather(WeatherCondition.CLEAR, 5.0), noon).weights)
        assertEquals(mapOf("bright" to 1.0), mapper.moodOf(weather(WeatherCondition.CLEAR, 27.9), noon).weights)
        assertEquals(mapOf("bright" to 1.0, "energetic" to 0.5), mapper.moodOf(weather(WeatherCondition.CLEAR, 28.0), noon).weights)
    }

    @Test
    fun `atLeast와 below를 함께 쓰면 그 사이 구간이고 음수는 합한 뒤 0 이하면 빠진다`() {
        val table = weatherTable.copy(
            temperature = listOf(
                WeatherMoodTable.TemperatureRule(below = 5.0, mood = mapOf("bright" to -0.4, "calm" to 0.5)),
                WeatherMoodTable.TemperatureRule(atLeast = 5.0, below = 15.0, mood = mapOf("bright" to -2.0)),
            ),
        )
        val mapper = RuleWeatherMoodMapper(table, moodTable.moods.toSet())
        val noon = LocalTime.of(12, 0)

        // 맑음 bright 1.0 + 추위 bright -0.4 = 0.6
        assertEquals(0.6, mapper.moodOf(weather(WeatherCondition.CLEAR, 2.0), noon).weights.getValue("bright"), 1e-9)
        // 5~15도: bright 1.0 - 2.0 < 0 이라 빠진다
        assertEquals(emptyMap(), mapper.moodOf(weather(WeatherCondition.CLEAR, 10.0), noon).weights)
        assertEquals(mapOf("bright" to 1.0), mapper.moodOf(weather(WeatherCondition.CLEAR, 15.0), noon).weights)
    }

    @Test
    fun `기온 구간에 범위가 없거나 거꾸로면 로드에 실패한다`() {
        val empty = weatherTable.copy(temperature = listOf(WeatherMoodTable.TemperatureRule(mood = mapOf("calm" to 1.0))))
        val reversed = weatherTable.copy(
            temperature = listOf(WeatherMoodTable.TemperatureRule(atLeast = 15.0, below = 5.0, mood = mapOf("calm" to 1.0))),
        )

        assertFailsWith<IllegalStateException> { RuleWeatherMoodMapper(empty, moodTable.moods.toSet()) }
        assertFailsWith<IllegalStateException> { RuleWeatherMoodMapper(reversed, moodTable.moods.toSet()) }
    }

    @Test
    fun `22시부터 5시 구간은 새벽 2시에도 적용되고 5시에는 다음 구간이다`() {
        val mapper = RuleWeatherMoodMapper(weatherTable, moodTable.moods.toSet())
        val clear = weather(WeatherCondition.CLEAR, 15.0)

        assertEquals(mapOf("bright" to 1.0, "dreamy" to 0.5), mapper.moodOf(clear, LocalTime.of(2, 0)).weights)
        assertEquals(mapOf("bright" to 1.3), mapper.moodOf(clear, LocalTime.of(5, 0)).weights.mapValues { Math.round(it.value * 10) / 10.0 })
    }

    @Test
    fun `날씨 상태 8종 중 하나라도 없으면 로드에 실패한다`() {
        val broken = weatherTable.copy(conditions = weatherTable.conditions - "UNKNOWN")
        val e = assertFailsWith<IllegalStateException> { RuleWeatherMoodMapper(broken, moodTable.moods.toSet()) }
        assertTrue("UNKNOWN" in e.message.orEmpty())
    }

    @Test
    fun `날씨 규칙에 정의 안 된 무드 키가 있으면 로드에 실패한다`() {
        assertFailsWith<IllegalStateException> { RuleWeatherMoodMapper(weatherTable, setOf("calm")) }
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
    fun `가수 사전을 읽어 장르·결은 소문자로 맞추고 기본 스토어는 us다`() {
        val registry = seed(
            """{"artists": [
              {"name": "Mk.gee", "genres": ["Shoegaze"], "vibes": ["vibe:Warm-Analog"], "related": ["검정치마"]},
              {"name": "검정치마", "aliases": ["The Black Skirts"], "store": "jp"}
            ]}""",
        ).toRegistry(taxonomyTable, moodTable)

        val mkgee = registry.findByArtist("Mk.gee")!!
        assertEquals(setOf("shoegaze"), mkgee.genres)
        assertEquals(setOf("vibe:warm-analog"), mkgee.vibes)
        assertEquals("us", mkgee.store)
        assertEquals("jp", registry.findByArtist("The Black Skirts")?.store)
    }

    @Test
    fun `장르 분류 표에 없는 장르나 무드 표에 없는 결이 있으면 실패한다`() {
        assertFailsWith<IllegalStateException> {
            seed("""{"artists": [{"name": "A", "genres": ["hyperpop"]}]}""").toRegistry(taxonomyTable, moodTable)
        }
        assertFailsWith<IllegalStateException> {
            seed("""{"artists": [{"name": "A", "vibes": ["vibe:unknown"]}]}""").toRegistry(taxonomyTable, moodTable)
        }
        // 무드 표에 있어도 vibe: 접두어가 없으면 결이 아니다
        assertFailsWith<IllegalStateException> {
            seed("""{"artists": [{"name": "A", "vibes": ["dream pop"]}]}""").toRegistry(taxonomyTable, moodTable)
        }
    }
}
