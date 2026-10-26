package com.musicsearch.back.infrastructure.discogs

import com.musicsearch.back.domain.catalog.CatalogImportSource
import com.musicsearch.back.domain.catalog.SourceArtist
import com.musicsearch.back.domain.catalog.SourceRelease
import com.musicsearch.back.domain.catalog.SourceTrack
import java.io.BufferedInputStream
import java.io.InputStream
import java.nio.file.Files
import java.nio.file.Path
import java.util.zip.GZIPInputStream
import javax.xml.stream.XMLInputFactory
import javax.xml.stream.XMLStreamConstants
import javax.xml.stream.XMLStreamReader

/**
 * Discogs 월간 덤프(`discogs_YYYYMMDD_releases.xml(.gz)`, CC0) 리더 (ADR-0011).
 *
 * 수십 GB XML이라 StAX로 한 발매씩 흘려보낸다. 읽는 것은 발매 아티스트, 장르·스타일, 발매일, 트랙(곡명, 트랙별 아티스트)뿐이다.
 * Discogs 고유 표기는 여기서 정리한다: 동명이인 구분 번호(` (2)`)는 [SourceArtist.variant]로 떼어 내고,
 * 이름 변형 표시(끝의 `*`)와 알 수 없는 월일(`-00`)은 지운다.
 * 헤딩·인덱스 트랙과 제목이 빈 트랙은 건너뛴다. 형식·장르로 발매 성격(비공식, 영상 전용, 비음악, 시험·홍보용, 정식 묶음)을 표시한다.
 * 저장소는 모른다.
 */
class DiscogsDumpReader(private val dumpPath: Path) : CatalogImportSource {

    override fun forEachRelease(limit: Int?, action: (SourceRelease) -> Unit) {
        open().use { input ->
            val reader = xmlFactory().createXMLStreamReader(input)
            try {
                read(reader, limit, action)
            } finally {
                reader.close()
            }
        }
    }

    private fun read(reader: XMLStreamReader, limit: Int?, action: (SourceRelease) -> Unit) {
        // 수십억 개 요소를 지나가므로 경로는 리스트를 매번 합치지 않고 문자열을 덧붙이고 잘라 낸다
        var path = ""
        val text = StringBuilder()
        var release: ReleaseBuilder? = null
        var track: TrackBuilder? = null
        var emitted = 0

        while (reader.hasNext() && (limit == null || emitted < limit)) {
            when (reader.next()) {
                XMLStreamConstants.START_ELEMENT -> {
                    path = if (path.isEmpty()) reader.localName else path + "/" + reader.localName
                    text.setLength(0)
                    when (path) {
                        RELEASE -> release = ReleaseBuilder()
                        TRACK -> track = TrackBuilder()
                        FORMAT -> reader.getAttributeValue(null, "name")?.let { release?.formats?.add(it.trim().lowercase()) }
                    }
                }
                XMLStreamConstants.CHARACTERS, XMLStreamConstants.CDATA -> text.append(reader.text)
                XMLStreamConstants.END_ELEMENT -> {
                    val value = text.toString().trim()
                    when (path) {
                        RELEASE_ARTIST -> release?.artists?.add(cleanArtist(value))
                        GENRE, STYLE -> if (value.isNotEmpty()) release?.genres?.add(value)
                        RELEASED -> release?.releaseDate = cleanDate(value)
                        FORMAT_DESCRIPTION -> release?.descriptions?.add(value.lowercase())
                        MASTER_ID -> if (value.isNotEmpty()) release?.grouped = true
                        TRACK_TITLE -> track?.title = value
                        TRACK_TYPE -> track?.type = value
                        TRACK_ARTIST -> track?.artists?.add(cleanArtist(value))
                        TRACK -> {
                            track?.build()?.let { release?.tracks?.add(it) }
                            track = null
                        }
                        RELEASE -> {
                            release?.build()?.let(action)
                            release = null
                            emitted++
                        }
                    }
                    path = path.substring(0, path.lastIndexOf('/').coerceAtLeast(0))
                    text.setLength(0)
                }
            }
        }
    }

    private class ReleaseBuilder {
        val artists = mutableListOf<SourceArtist>()
        val genres = linkedSetOf<String>()
        var releaseDate: String? = null
        val formats = mutableListOf<String>()
        val descriptions = mutableSetOf<String>()
        var grouped = false
        val tracks = mutableListOf<SourceTrack>()

        fun build() = SourceRelease(
            artists = artists.filter { it.name.isNotEmpty() },
            genres = genres,
            releaseDate = releaseDate,
            tracks = tracks,
            official = UNOFFICIAL !in descriptions,
            videoOnly = formats.isNotEmpty() && formats.all { it in VIDEO_FORMATS },
            nonMusic = genres.any { it.lowercase() in NON_MUSIC_GENRES },
            nonRetail = descriptions.any { it in NON_RETAIL },
            grouped = grouped,
        )
    }

    private class TrackBuilder {
        var title = ""
        var type = ""
        val artists = mutableListOf<SourceArtist>()

        fun build(): SourceTrack? =
            if (title.isBlank() || type in SKIPPED_TYPES) null else SourceTrack(title, artists.filter { it.name.isNotEmpty() })
    }

    private fun open(): InputStream {
        val raw = BufferedInputStream(Files.newInputStream(dumpPath), BUFFER_SIZE)
        return if (dumpPath.fileName.toString().endsWith(".gz")) GZIPInputStream(raw, BUFFER_SIZE) else raw
    }

    // 외부 엔티티·DTD를 끄고(XXE 방지) 긴 텍스트는 한 번에 받는다
    private fun xmlFactory(): XMLInputFactory = XMLInputFactory.newInstance().apply {
        setProperty(XMLInputFactory.SUPPORT_DTD, false)
        setProperty(XMLInputFactory.IS_SUPPORTING_EXTERNAL_ENTITIES, false)
        setProperty(XMLInputFactory.IS_COALESCING, true)
    }

    private companion object {
        const val BUFFER_SIZE = 1 shl 16
        const val RELEASE = "releases/release"
        const val RELEASE_ARTIST = "releases/release/artists/artist/name"
        const val GENRE = "releases/release/genres/genre"
        const val STYLE = "releases/release/styles/style"
        const val RELEASED = "releases/release/released"
        const val FORMAT = "releases/release/formats/format"
        const val FORMAT_DESCRIPTION = "releases/release/formats/format/descriptions/description"
        const val MASTER_ID = "releases/release/master_id"
        const val UNOFFICIAL = "unofficial release"

        // Discogs 형식·장르 이름을 도메인의 발매 성격으로 옮기는 표 (REC-001 선택 기준 ②~④)
        val VIDEO_FORMATS = setOf(
            "dvd", "dvdr", "hd dvd", "hd dvd-r", "blu-ray", "blu-ray-r", "vhs", "betamax", "video8", "minidv",
            "laserdisc", "selectavision", "vhd", "umd", "video 2000", "cdv", "vcd", "svcd",
        )
        val NON_MUSIC_GENRES = setOf("non-music", "interview", "spoken word", "comedy", "concert film", "music video")
        val NON_RETAIL = setOf("test pressing", "white label")
        const val TRACK = "releases/release/tracklist/track"
        const val TRACK_TITLE = "releases/release/tracklist/track/title"
        const val TRACK_TYPE = "releases/release/tracklist/track/type_"
        const val TRACK_ARTIST = "releases/release/tracklist/track/artists/artist/name"
        val SKIPPED_TYPES = setOf("heading", "index")
        val DISAMBIGUATION = Regex("""^(.*?)\s+\((\d+)\)$""")
        val UNKNOWN_DATE_PART = Regex("""(-00)+$""")

        fun cleanArtist(raw: String): SourceArtist {
            val name = raw.trim().removeSuffix("*").trim()
            val match = DISAMBIGUATION.find(name) ?: return SourceArtist(name)
            return SourceArtist(match.groupValues[1].trim(), match.groupValues[2])
        }

        fun cleanDate(value: String): String? = value.replace(UNKNOWN_DATE_PART, "").takeIf { it.isNotEmpty() && it != "0000" }
    }
}
