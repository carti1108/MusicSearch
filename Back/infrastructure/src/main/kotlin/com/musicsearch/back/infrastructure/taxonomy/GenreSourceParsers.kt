package com.musicsearch.back.infrastructure.taxonomy

import com.fasterxml.jackson.databind.JsonNode
import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import java.util.Locale

/** MusicBrainz `/ws/2/genre/all` 한 페이지 */
data class MusicBrainzPage(val total: Int, val genres: List<MusicBrainzGenre>)

/** MusicBrainz·Wikidata 응답 본문을 읽는다 (ADR-0021) */
object GenreSourceParsers {
    private val mapper = jacksonObjectMapper()

    fun musicBrainzPage(body: String): MusicBrainzPage {
        val root = mapper.readTree(body)
        val genres = root.path("genres").map { node ->
            MusicBrainzGenre(id = node.path("id").asText(), name = node.path("name").asText().trim().lowercase(Locale.ROOT))
        }
        return MusicBrainzPage(total = root.path("genre-count").asInt(), genres = genres.filter { it.id.isNotBlank() && it.name.isNotBlank() })
    }

    /** SPARQL 결과의 `from`·`to`·`kind` 열. `kind`가 `parent`·`influence`가 아니면 버린다 */
    fun wikidataLinks(body: String): List<WikidataGenreLink> =
        mapper.readTree(body).path("results").path("bindings").mapNotNull { row ->
            val kind = when (row.value("kind")) {
                "parent" -> WikidataGenreLink.Kind.PARENT
                "influence" -> WikidataGenreLink.Kind.INFLUENCE
                else -> return@mapNotNull null
            }
            WikidataGenreLink(fromMbid = row.value("from"), toMbid = row.value("to"), kind = kind)
        }

    private fun JsonNode.value(column: String): String = path(column).path("value").asText()
}
