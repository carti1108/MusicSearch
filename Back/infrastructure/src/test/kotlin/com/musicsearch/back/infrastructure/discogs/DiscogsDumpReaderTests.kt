package com.musicsearch.back.infrastructure.discogs

import com.musicsearch.back.domain.catalog.SourceArtist
import com.musicsearch.back.domain.catalog.SourceRelease
import com.musicsearch.back.domain.catalog.SourceTrack
import org.junit.jupiter.api.io.TempDir
import java.nio.file.Files
import java.nio.file.Path
import java.util.zip.GZIPOutputStream
import kotlin.test.Test
import kotlin.test.assertEquals

class DiscogsDumpReaderTests {

    @TempDir
    lateinit var dir: Path

    // 2026-10 덤프 구조를 본뜬 픽스처 (extraartists, videos 등 쓰지 않는 요소 포함)
    private val xml = """
        <releases>
        <release id="1"><artists><artist><id>9</id><name>Daft Punk (2)</name></artist></artists><title>Random Access Memories</title>
          <extraartists><artist><id>5</id><name>Nile Rodgers</name><role>Guitar</role></artist></extraartists>
          <genres><genre>Electronic</genre><genre>Funk / Soul</genre></genres><styles><style>Disco</style><style>Synth-pop</style></styles>
          <released>2013-05-17</released><master_id is_main_release="true">556257</master_id>
          <tracklist>
            <track><position></position><title>Side A</title><type_>heading</type_></track>
            <track><position>A1</position><title>Give Life Back to Music</title><duration>4:34</duration></track>
            <track><position>A2</position><title>Get Lucky</title><artists><artist><name>Daft Punk (2)</name></artist><artist><name>Pharrell Williams</name></artist></artists></track>
            <track><position>A3</position><title>  </title></track>
          </tracklist>
          <videos><video src="x"><title>ignored</title></video></videos>
        </release>
        <release id="2"><artists><artist><name>Various</name></artist></artists><title>Hits</title>
          <genres><genre>Pop</genre></genres><released>1998-06-00</released>
          <formats><format name="CD" qty="1"><descriptions><description>Compilation</description><description>Unofficial Release</description></descriptions></format></formats>
          <tracklist><track><position>1</position><title>Song</title><artists><artist><name>Beyoncé*</name></artist></artists></track></tracklist>
        </release>
        <release id="3"><artists><artist><name>Nobody</name></artist></artists><title>X</title><released></released>
          <tracklist><track><position>1</position><title>Y</title></track></tracklist>
        </release>
        <release id="4"><artists><artist><name>IU (3)</name></artist></artists><title>Fan Meeting DVD</title>
          <formats><format name="DVD" qty="1"><descriptions><description>PAL</description></descriptions></format></formats>
          <genres><genre>Pop</genre></genres><tracklist><track><position>1</position><title>Song</title></track></tracklist>
        </release>
        <release id="5"><artists><artist><name>IU (3)</name></artist></artists><title>CD + DVD</title>
          <formats><format name="CD" qty="1"/><format name="DVD" qty="1"/></formats>
          <genres><genre>Non-Music</genre></genres><styles><style>Interview</style></styles>
          <tracklist><track><position>1</position><title>Talk</title></track></tracklist>
        </release>
        <release id="6"><artists><artist><name>IU (3)</name></artist></artists><title>Promo</title>
          <formats><format name="Vinyl" qty="1"><descriptions><description>Test Pressing</description></descriptions></format></formats>
          <tracklist><track><position>1</position><title>Song</title></track></tracklist>
        </release>
        </releases>
    """.trimIndent()

    private fun write(name: String, gzip: Boolean = false): Path {
        val file = dir.resolve(name)
        if (gzip) GZIPOutputStream(Files.newOutputStream(file)).use { it.write(xml.toByteArray()) } else Files.writeString(file, xml)
        return file
    }

    private fun readAll(path: Path, limit: Int? = null): List<SourceRelease> =
        mutableListOf<SourceRelease>().also { list -> DiscogsDumpReader(path).forEachRelease(limit) { list += it } }

    @Test
    fun `발매의 아티스트 장르 스타일 발매일과 실제 곡만 읽는다`() {
        val first = readAll(write("dump.xml")).first()

        assertEquals(listOf(SourceArtist("Daft Punk", variant = "2")), first.artists) // 구분 번호는 따로, extraartists 무시
        assertEquals(setOf("Electronic", "Funk / Soul", "Disco", "Synth-pop"), first.genres)
        assertEquals("2013-05-17", first.releaseDate)
        assertEquals(
            listOf(
                SourceTrack("Give Life Back to Music"),
                SourceTrack("Get Lucky", listOf(SourceArtist("Daft Punk", variant = "2"), SourceArtist("Pharrell Williams"))),
            ),
            first.tracks, // 헤딩과 빈 제목 제외
        )
    }

    @Test
    fun `알 수 없는 월일은 지우고 아티스트 끝의 별표를 지운다`() {
        val releases = readAll(write("dump.xml"))

        assertEquals("1998-06", releases[1].releaseDate)
        assertEquals(listOf(true, false, true, true, true, true), releases.map { it.official }) // Unofficial Release 표시
        assertEquals(listOf(SourceArtist("Beyoncé")), releases[1].tracks.single().artists)
        assertEquals(null, releases[2].releaseDate)
    }

    @Test
    fun `형식과 장르로 영상 전용 비음악 시험용 정식 묶음 여부를 표시한다`() {
        val releases = readAll(write("dump.xml"))

        assertEquals(listOf(true, false, false, false, false, false), releases.map { it.grouped }) // master_id 있음
        assertEquals(listOf(false, false, false, true, false, false), releases.map { it.videoOnly }) // DVD뿐 (CD+DVD는 아님)
        assertEquals(listOf(false, false, false, false, true, false), releases.map { it.nonMusic }) // Non-Music, Interview
        assertEquals(listOf(false, false, false, false, false, true), releases.map { it.nonRetail }) // Test Pressing
    }

    @Test
    fun `gz 압축 덤프도 읽는다`() {
        assertEquals(6, readAll(write("dump.xml.gz", gzip = true)).size)
    }

    @Test
    fun `limit을 주면 앞에서부터 그만큼만 읽는다`() {
        assertEquals(listOf("Daft Punk"), readAll(write("dump.xml"), limit = 1).flatMap { it.artists }.map { it.name })
    }
}
