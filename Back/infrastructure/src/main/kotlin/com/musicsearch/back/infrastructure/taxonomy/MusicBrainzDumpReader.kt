package com.musicsearch.back.infrastructure.taxonomy

import org.apache.commons.compress.archivers.tar.TarArchiveInputStream
import org.apache.commons.compress.compressors.bzip2.BZip2CompressorInputStream
import java.io.BufferedInputStream
import java.io.InputStream
import java.util.Locale

/** MusicBrainz가 직접 관리하는 장르 사이 관계. `type`은 `link_type.name`, `phrase`는 `entity0 phrase entity1`로 읽는 문구 */
data class MusicBrainzGenreRelation(val fromMbid: String, val toMbid: String, val type: String, val phrase: String)

/** 덤프에서 뽑은 장르와 장르 관계 */
data class MusicBrainzDump(val genres: List<MusicBrainzGenre>, val relations: List<MusicBrainzGenreRelation>)

/**
 * MusicBrainz 전체 덤프(`mbdump.tar.bz2`, CC0)를 받으며 장르 관계만 읽는다 (ADR-0021).
 *
 * 덤프 안 표는 이름 순이라 `genre` → `l_genre_genre` → `link` → `link_type` 순서로 나온다.
 * `link_type`을 읽으면 바로 멈추므로 뒤쪽의 큰 표(`recording`, `release` 등)는 받지 않는다.
 * 표는 PostgreSQL COPY 형식(탭 구분, 빈 값 `\N`)이다.
 */
object MusicBrainzDumpReader {
    private const val GENRE = "mbdump/genre"
    private const val GENRE_LINKS = "mbdump/l_genre_genre"
    private const val LINK = "mbdump/link"
    private const val LINK_TYPE = "mbdump/link_type"

    fun read(input: InputStream): MusicBrainzDump {
        val genres = linkedMapOf<String, MusicBrainzGenre>()
        val genreLinks = mutableListOf<Triple<String, String, String>>()
        val linkTypeOf = mutableMapOf<String, String>()
        val types = mutableMapOf<String, Pair<String, String>>()
        val tar = TarArchiveInputStream(BZip2CompressorInputStream(BufferedInputStream(input), true))
        while (true) {
            val entry = tar.nextEntry ?: break
            when (entry.name) {
                GENRE -> rows(tar) { c -> genres[c[0]] = MusicBrainzGenre(id = c[1], name = c[2].trim().lowercase(Locale.ROOT)) }
                GENRE_LINKS -> rows(tar) { c -> genreLinks += Triple(c[1], c[2], c[3]) }
                LINK -> {
                    val needed = genreLinks.map { it.first }.toSet()
                    rows(tar) { c -> if (c[0] in needed) linkTypeOf[c[0]] = c[1] }
                }
                LINK_TYPE -> {
                    rows(tar) { c -> if (c[4] == "genre" && c[5] == "genre") types[c[0]] = c[6] to c[8] }
                    break
                }
            }
        }
        check(types.isNotEmpty()) { "MusicBrainz 덤프: 장르 관계 종류(link_type)를 찾지 못했다" }
        val relations = genreLinks.mapNotNull { (link, from, to) ->
            val (type, phrase) = linkTypeOf[link]?.let(types::get) ?: return@mapNotNull null
            val fromGenre = genres[from] ?: return@mapNotNull null
            val toGenre = genres[to] ?: return@mapNotNull null
            MusicBrainzGenreRelation(fromGenre.id, toGenre.id, type, phrase)
        }
        return MusicBrainzDump(genres.values.toList(), relations)
    }

    /** 엔트리 하나를 줄 단위로 읽는다. 바깥 tar 스트림은 닫지 않는다 */
    private fun rows(tar: TarArchiveInputStream, onRow: (List<String>) -> Unit) {
        tar.bufferedReader(Charsets.UTF_8).let { reader ->
            while (true) {
                val line = reader.readLine() ?: break
                if (line.isNotEmpty()) onRow(line.split('\t'))
            }
        }
    }
}
