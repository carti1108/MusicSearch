package com.musicsearch.back.infrastructure.taxonomy

import com.musicsearch.back.infrastructure.table.GenreTaxonomyTable

/** MusicBrainz 장르 하나 (ADR-0021). 이름은 앞뒤 공백을 지운 소문자 */
data class MusicBrainzGenre(val id: String, val name: String)

/** Wikidata에서 받은 장르 사이 연결. 양 끝은 MusicBrainz 장르 id(P8052)다 (ADR-0021) */
data class WikidataGenreLink(val fromMbid: String, val toMbid: String, val kind: Kind) {
    enum class Kind {
        /** P279 하위 분류: `to`가 상위 장르 */
        PARENT,

        /** P737 영향받음: 관련 장르로 본다 */
        INFLUENCE,
    }
}

/**
 * AI 초안과 사람이 고친 값 (`overrides.json`, ADR-0021). 키는 사전에 있는 장르 이름이다.
 *
 * `category`는 다른 출처보다 우선하고, `parents`·`related`는 다른 출처의 연결에 더한다.
 * `categories`는 기존 대분류 뒤에 더할 대분류, `excluded`는 사전에서 뺄 음악 아닌 MusicBrainz 장르 이름이다 (REC-001).
 * `merged`는 기존 장르 이름 → 같은 뜻의 장르 이름이고, 기존 장르는 대상 장르의 별칭이 된다 (REC-001).
 * `mergedCategories`는 없앨 기존 대분류 → 그 장르들을 옮길 대분류다 (REC-001).
 */
data class GenreTaxonomyOverrides(
    val genres: Map<String, Override> = emptyMap(),
    val categories: List<String> = emptyList(),
    val excluded: List<String> = emptyList(),
    val merged: Map<String, String> = emptyMap(),
    val mergedCategories: Map<String, String> = emptyMap(),
) {
    data class Override(
        val category: String? = null,
        val parents: List<String> = emptyList(),
        val related: List<String> = emptyList(),
    )
}

/** 장르 사전을 만드는 입력 전부. 네트워크 없이 저장된 파일에서 읽는다 */
data class GenreTaxonomySources(
    val legacy: GenreTaxonomyTable,
    val musicBrainz: List<MusicBrainzGenre>,
    val wikidata: List<WikidataGenreLink>,
    val overrides: GenreTaxonomyOverrides,
    val musicBrainzRelations: List<MusicBrainzGenreRelation> = emptyList(),
    val wikipedia: List<WikipediaGenreLinks> = emptyList(),
)

/** 저장 파일 `musicbrainz-genres.json` */
data class MusicBrainzSnapshot(val genres: List<MusicBrainzGenre> = emptyList())

/** 저장 파일 `wikidata-relations.json` */
data class WikidataSnapshot(val links: List<WikidataGenreLink> = emptyList())

/** 저장 파일 `musicbrainz-relations.json`: 덤프에서 뽑은 장르 관계 */
data class MusicBrainzRelationsSnapshot(val relations: List<MusicBrainzGenreRelation> = emptyList())

/**
 * 영어 Wikipedia 장르 정보 상자에서 받은 연결 (ADR-0022). 모든 값은 MusicBrainz 장르 id다.
 *
 * `origins`는 이 장르의 뿌리(상위 장르), `subgenres`·`derivatives`는 이 장르에 속한 장르, `fusions`는 이 장르를 뿌리로 갖는 장르.
 */
data class WikipediaGenreLinks(
    val mbid: String,
    val origins: List<String> = emptyList(),
    val subgenres: List<String> = emptyList(),
    val derivatives: List<String> = emptyList(),
    val fusions: List<String> = emptyList(),
)

/** 영어 Wikipedia 장르 문서 하나의 정보 상자 링크 (리다이렉트 풀기 전 제목) */
data class WikipediaPage(val title: String, val links: WikipediaInfoboxLinks)

/**
 * 저장 파일 `wikipedia-infoboxes.json`: 받은 그대로의 원본 (ADR-0022). 장르와 잇는 일은 [WikipediaLinkResolver]가 한다.
 *
 * @property titles Wikidata 사이트링크의 문서 제목 → MusicBrainz 장르 id들
 * @property redirects 정보 상자 링크 대상 제목 → 리다이렉트를 푼 제목 (바뀐 것만)
 * @property pages 사이트링크 제목 그대로 열린(리다이렉트가 아닌) 문서만
 */
data class WikipediaSnapshot(
    val titles: Map<String, List<String>> = emptyMap(),
    val redirects: Map<String, String> = emptyMap(),
    val pages: List<WikipediaPage> = emptyList(),
)
