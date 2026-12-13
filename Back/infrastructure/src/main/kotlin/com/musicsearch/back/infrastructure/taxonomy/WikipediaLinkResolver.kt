package com.musicsearch.back.infrastructure.taxonomy

import java.util.Locale

/**
 * Wikipedia 원본을 MusicBrainz 장르 연결로 바꾼다 (ADR-0022).
 *
 * - 문서의 주인은 그 문서 제목을 사이트링크로 가진 장르다. 다른 제목에서 리다이렉트로 넘어온 장르는 주인이 아니다.
 * - 링크 대상은 그 제목을 사이트링크로 가진 장르를 먼저 찾고, 없으면 리다이렉트를 푼 제목으로 찾는다.
 * - 한 제목을 여러 장르가 쓰면 이름이 제목과 같은 장르만 고르고, 없으면 잇지 않는다.
 */
object WikipediaLinkResolver {
    private val parenthetical = Regex("\\s*\\([^)]*\\)$")
    private val nonWord = Regex("[^\\p{L}\\p{N}]")

    fun resolve(snapshot: WikipediaSnapshot, genres: List<MusicBrainzGenre>): List<WikipediaGenreLinks> {
        val nameOf = genres.associate { it.id to key(it.name) }
        fun pick(title: String?): String? {
            val candidates = snapshot.titles[title ?: return null].orEmpty().filter { it in nameOf }
            return candidates.singleOrNull() ?: candidates.firstOrNull { nameOf[it] == key(title) }
        }
        fun ids(titles: List<String>) = titles.mapNotNull { pick(it) ?: pick(snapshot.redirects[it]) }.distinct()
        return snapshot.pages.mapNotNull { page ->
            val owner = pick(page.title) ?: return@mapNotNull null
            val l = page.links
            WikipediaGenreLinks(owner, ids(l.origins) - owner, ids(l.subgenres) - owner, ids(l.derivatives) - owner, ids(l.fusions) - owner)
                .takeIf { it.origins.isNotEmpty() || it.subgenres.isNotEmpty() || it.derivatives.isNotEmpty() || it.fusions.isNotEmpty() }
        }.sortedBy { it.mbid }
    }

    private fun key(name: String) = name.replace(parenthetical, "").lowercase(Locale.ROOT).replace("&", "and").replace(nonWord, "")
}
