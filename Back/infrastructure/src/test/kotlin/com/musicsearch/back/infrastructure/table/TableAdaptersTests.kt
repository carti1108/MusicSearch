package com.musicsearch.back.infrastructure.table

import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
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
        val taxonomy = FileGenreTaxonomy(taxonomyTable, parentLookup = { error("부르면 안 됨") })

        assertEquals("indie", taxonomy.categoryOf("shoegaze")) // 표의 키는 소문자로 맞춘다
        assertEquals("rock", taxonomy.categoryOf("rock"))
    }

    @Test
    fun `표에 없는 장르는 부모를 따라 올라가 대분류를 찾는다`() {
        val parents = mapOf("nu-gaze" to setOf("blackgaze"), "blackgaze" to setOf("shoegaze"))
        val taxonomy = FileGenreTaxonomy(taxonomyTable, parentLookup = { parents[it].orEmpty() })

        assertEquals("indie", taxonomy.categoryOf("nu-gaze"))
    }

    @Test
    fun `부모 조회가 실패하거나 깊이 5를 넘으면 미분류다`() {
        val failing = FileGenreTaxonomy(taxonomyTable, parentLookup = { throw IllegalStateException("DB 오류") })
        assertNull(failing.categoryOf("nu-gaze"))

        // g0 -> g1 -> ... -> g5 -> rock : rock은 6단계 위
        val chain = (0..5).associate { "g$it" to setOf(if (it == 5) "rock" else "g${it + 1}") }
        val deep = FileGenreTaxonomy(taxonomyTable, parentLookup = { chain[it].orEmpty() }, maxDepth = 5)
        assertNull(deep.categoryOf("g0"))
        assertEquals("rock", deep.categoryOf("g1"))
    }

    @Test
    fun `순환하는 부모 관계에서도 끝난다`() {
        val cycle = mapOf("a" to setOf("b"), "b" to setOf("a"))
        assertNull(FileGenreTaxonomy(taxonomyTable, parentLookup = { cycle[it].orEmpty() }).categoryOf("a"))
    }

    @Test
    fun `미분류는 캐시하지 않아 부모 관계가 늘면 다시 풀린다`() {
        val parents = mutableMapOf<String, Set<String>>()
        val taxonomy = FileGenreTaxonomy(taxonomyTable, parentLookup = { parents[it].orEmpty() })
        assertNull(taxonomy.categoryOf("nu-gaze"))

        parents["nu-gaze"] = setOf("shoegaze")

        assertEquals("indie", taxonomy.categoryOf("nu-gaze"))
    }

    @Test
    fun `대분류 목록에 없는 대분류로 매핑하면 로드에 실패한다`() {
        val broken = GenreTaxonomyTable(categories = listOf("indie"), genreToCategory = mapOf("rock" to "rock"))
        assertFailsWith<IllegalStateException> { FileGenreTaxonomy(broken, parentLookup = { emptySet() }) }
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
}
