package com.musicsearch.back.infrastructure.taxonomy

/** 장르 정보 상자 칸별 링크 대상 문서 제목 (리다이렉트 풀기 전) */
data class WikipediaInfoboxLinks(
    val origins: List<String>,
    val subgenres: List<String>,
    val derivatives: List<String>,
    val fusions: List<String>,
)

/**
 * 영어 Wikipedia 문서의 `{{Infobox music genre}}`에서 뿌리·하위·파생·융합 장르 링크를 뽑는다 (ADR-0022).
 *
 * 각주(`<ref>`)와 주석을 먼저 지우고, 정보 상자 안 최상위 `|` 칸만 본다. `File:`처럼 이름공간이 붙은 링크와
 * 문단 링크의 `#` 뒤는 버린다.
 */
object WikipediaInfoboxParser {
    private val comments = Regex("<!--.*?-->", RegexOption.DOT_MATCHES_ALL)
    private val refs = Regex("<ref[^>]*/>|<ref[^>]*>.*?</ref>", setOf(RegexOption.DOT_MATCHES_ALL, RegexOption.IGNORE_CASE))
    private val infoboxStart = Regex("\\{\\{\\s*Infobox music genre", RegexOption.IGNORE_CASE)
    private val link = Regex("\\[\\[([^\\[\\]|]+)(?:\\|[^\\[\\]]*)?]]")

    fun parse(wikitext: String): WikipediaInfoboxLinks? {
        val text = wikitext.replace(comments, "").replace(refs, "")
        val start = infoboxStart.find(text)?.range?.first ?: return null
        val fields = topLevelFields(templateBody(text, start) ?: return null)
        fun links(key: String) = fields[key].orEmpty().let { value ->
            link.findAll(value).map { it.groupValues[1].substringBefore('#').trim() }
                .filter { it.isNotEmpty() && ':' !in it }
                .distinct().toList()
        }
        return WikipediaInfoboxLinks(
            origins = links("stylistic_origins"),
            subgenres = links("subgenres"),
            derivatives = links("derivatives"),
            fusions = links("fusiongenres"),
        )
    }

    /** `{{`와 `}}`의 짝을 맞춰 틀 안쪽 글을 준다. 짝이 맞지 않으면 null */
    private fun templateBody(text: String, start: Int): String? {
        var depth = 0
        var i = start
        while (i < text.length - 1) {
            when (text.substring(i, i + 2)) {
                "{{" -> { depth++; i += 2; continue }
                "}}" -> { depth--; if (depth == 0) return text.substring(start + 2, i); i += 2; continue }
            }
            i++
        }
        return null
    }

    /** 틀이나 링크 안이 아닌 `|`로 나눈 `이름 = 값` 칸 */
    private fun topLevelFields(body: String): Map<String, String> {
        val parts = mutableListOf<String>()
        val current = StringBuilder()
        var templates = 0
        var links = 0
        var i = 0
        while (i < body.length) {
            val pair = if (i < body.length - 1) body.substring(i, i + 2) else ""
            when {
                pair == "{{" -> { templates++; current.append(pair); i += 2; continue }
                pair == "}}" -> { templates--; current.append(pair); i += 2; continue }
                pair == "[[" -> { links++; current.append(pair); i += 2; continue }
                pair == "]]" -> { links--; current.append(pair); i += 2; continue }
                body[i] == '|' && templates == 0 && links == 0 -> { parts += current.toString(); current.clear() }
                else -> current.append(body[i])
            }
            i++
        }
        parts += current.toString()
        return parts.mapNotNull { part ->
            val key = part.substringBefore('=', "").trim().lowercase()
            if (key.isEmpty()) null else key to part.substringAfter('=')
        }.toMap()
    }
}
