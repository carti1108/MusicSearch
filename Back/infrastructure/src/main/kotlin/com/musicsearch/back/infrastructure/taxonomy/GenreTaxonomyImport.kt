package com.musicsearch.back.infrastructure.taxonomy

import com.fasterxml.jackson.core.util.DefaultPrettyPrinter
import com.fasterxml.jackson.core.util.Separators
import com.fasterxml.jackson.databind.SerializationFeature
import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import com.fasterxml.jackson.module.kotlin.readValue
import com.musicsearch.back.domain.recommendation.GenreMapCalculator
import com.musicsearch.back.infrastructure.table.FileGenreTaxonomy
import com.musicsearch.back.infrastructure.table.GenreLayoutTable
import com.musicsearch.back.infrastructure.table.GenreTaxonomyTable
import com.musicsearch.back.infrastructure.table.SeedArtistsTable
import java.nio.file.Files
import java.nio.file.Path
import kotlin.io.path.exists

/**
 * 장르 사전 가져오기 도구 (ADR-0021). Gradle 작업으로 손으로 실행한다.
 *
 * - `fetch <dataDir>`: MusicBrainz·Wikidata를 받아 `musicbrainz-genres.json`, `wikidata-relations.json`으로 저장
 * - `fetch-wikipedia <dataDir>`: 영어 Wikipedia 장르 정보 상자 연결을 `wikipedia-infoboxes.json`으로 저장
 * - `fetch-dump <dataDir>`: MusicBrainz 전체 덤프에서 장르 관계를 뽑아 `musicbrainz-relations.json`으로 저장 (2~3GB를 받는다)
 * - `build <dataDir> <taxonomyPath>`: 저장 파일 + `legacy.json` + `overrides.json`을 합쳐 `report.json`을 쓰고,
 *   검토용으로 대분류가 정해진 장르만 담은 `draft-taxonomy.json`(커밋하지 않음)을 쓰고,
 *   미배정 장르가 없을 때만 장르 사전을 검증해 `taxonomyPath`에 쓴다
 * - `layout <taxonomyPath> <seedArtistsPath> <layoutPath>`: 장르 사전과 가수 사전으로 지도 좌표(t-SNE)를 계산해
 *   `layoutPath`에 쓴다 (ADR-0023). 장르 사전이나 가수 사전을 바꾸면 다시 실행한다
 */
fun main(args: Array<String>) {
    when (args.getOrNull(0)) {
        "fetch" -> GenreTaxonomyImport.fetch(Path.of(args[1]))
        "fetch-dump" -> GenreTaxonomyImport.fetchDump(Path.of(args[1]))
        "fetch-wikipedia" -> GenreTaxonomyImport.fetchWikipedia(Path.of(args[1]))
        "build" -> GenreTaxonomyImport.build(Path.of(args[1]), Path.of(args[2]))
        "layout" -> GenreTaxonomyImport.layout(Path.of(args[1]), Path.of(args[2]), Path.of(args[3]))
        else -> error(
            "사용법: fetch <dataDir> | fetch-dump <dataDir> | fetch-wikipedia <dataDir> | build <dataDir> <taxonomyPath>" +
                " | layout <taxonomyPath> <seedArtistsPath> <layoutPath>",
        )
    }
}

object GenreTaxonomyImport {
    private val mapper = jacksonObjectMapper()
        .enable(SerializationFeature.INDENT_OUTPUT)
        .enable(SerializationFeature.ORDER_MAP_ENTRIES_BY_KEYS)

    /** 손으로 쓴 기존 파일처럼 `"키": 값`으로 쓴다 (Jackson 기본은 `"키" : 값`) */
    private val writer = mapper.writer(
        DefaultPrettyPrinter(Separators.createDefaultInstance().withObjectFieldValueSpacing(Separators.Spacing.AFTER)),
    )

    fun layout(taxonomyPath: Path, seedArtistsPath: Path, layoutPath: Path) {
        val taxonomy = read<GenreTaxonomyTable>(taxonomyPath)
        val artists = read<SeedArtistsTable>(seedArtistsPath).toRegistry(taxonomy)
        val started = System.nanoTime()
        val layout = GenreMapCalculator().layout(taxonomy.toGenreGraph(), artists)
        val inputHash = GenreLayoutTable.inputHash(Files.readAllBytes(taxonomyPath), Files.readAllBytes(seedArtistsPath))
        write(layoutPath, GenreLayoutTable.from(layout, inputHash))
        println("지도 좌표 ${layout.coordinates.size}개 저장 (${(System.nanoTime() - started) / 1_000_000_000}초): $layoutPath")
    }

    fun fetch(dataDir: Path, fetcher: GenreSourceFetcher = GenreSourceFetcher()) {
        Files.createDirectories(dataDir)
        val genres = fetcher.musicBrainzGenres().sortedBy { it.name }
        write(dataDir.resolve(MUSICBRAINZ_FILE), MusicBrainzSnapshot(genres))
        val links = fetcher.wikidataLinks().distinct().sortedWith(compareBy({ it.fromMbid }, { it.toMbid }, { it.kind }))
        write(dataDir.resolve(WIKIDATA_FILE), WikidataSnapshot(links))
        println("MusicBrainz 장르 ${genres.size}개, Wikidata 연결 ${links.size}개 저장: $dataDir")
    }

    fun fetchDump(dataDir: Path, fetcher: GenreSourceFetcher = GenreSourceFetcher()) {
        Files.createDirectories(dataDir)
        val dump = fetcher.musicBrainzDump()
        val relations = dump.relations.distinct().sortedWith(compareBy({ it.fromMbid }, { it.toMbid }, { it.type }))
        write(dataDir.resolve(MUSICBRAINZ_RELATIONS_FILE), MusicBrainzRelationsSnapshot(relations))
        println("MusicBrainz 덤프: 장르 ${dump.genres.size}개, 관계 ${relations.size}개 저장 (종류 ${relations.groupingBy { it.type }.eachCount()})")
    }

    fun fetchWikipedia(dataDir: Path, fetcher: GenreSourceFetcher = GenreSourceFetcher()) {
        Files.createDirectories(dataDir)
        val snapshot = fetcher.wikipediaSnapshot()
        write(dataDir.resolve(WIKIPEDIA_FILE), snapshot)
        println("Wikipedia: 사이트링크 ${snapshot.titles.size}개, 정보 상자 ${snapshot.pages.size}개, 링크 리다이렉트 ${snapshot.redirects.size}개 저장")
    }

    fun build(dataDir: Path, taxonomyPath: Path) {
        val musicBrainz = read<MusicBrainzSnapshot>(dataDir.resolve(MUSICBRAINZ_FILE)).genres
        val sources = GenreTaxonomySources(
            legacy = read(dataDir.resolve(LEGACY_FILE)),
            musicBrainz = musicBrainz,
            wikidata = read<WikidataSnapshot>(dataDir.resolve(WIKIDATA_FILE)).links,
            overrides = dataDir.resolve(OVERRIDES_FILE).takeIf { it.exists() }?.let { read(it) } ?: GenreTaxonomyOverrides(),
            musicBrainzRelations = read<MusicBrainzRelationsSnapshot>(dataDir.resolve(MUSICBRAINZ_RELATIONS_FILE)).relations,
            wikipedia = WikipediaLinkResolver.resolve(read(dataDir.resolve(WIKIPEDIA_FILE)), musicBrainz),
        )
        val merged = GenreTaxonomyMerger.merge(sources)
        write(dataDir.resolve(REPORT_FILE), merged.report)
        write(dataDir.resolve(DRAFT_FILE), merged.table)
        println(summary(merged.report))
        check(merged.report.uncategorized.isEmpty()) {
            "대분류 미배정 ${merged.report.uncategorized.size}개라 장르 사전을 쓰지 않았다. ${dataDir.resolve(OVERRIDES_FILE)}에 대분류를 채운다"
        }
        merged.table.toGenreGraph()
        FileGenreTaxonomy(merged.table)
        write(taxonomyPath, merged.table)
        println("장르 사전 저장: $taxonomyPath")
    }

    private fun summary(report: GenreTaxonomyReport) = """
        장르 ${report.total}개 (출처 ${report.bySource})
        기존 장르 중 MusicBrainz와 겹침 ${report.legacyMatchedMusicBrainz}개, 기존에만 ${report.legacyOnly.size}개, 별칭 ${report.aliasCount}개
        상위 장르 있음 ${report.withParent}개, 연결 없음 ${report.isolated.size}개, 대분류 미배정 ${report.uncategorized.size}개
        순환이라 버린 연결 ${report.droppedCycleLinks.size}개, 풀지 못한 기존 참조 ${report.unresolvedReferences.size}개
    """.trimIndent()

    private inline fun <reified T> read(path: Path): T = mapper.readValue(path.toFile())

    private fun write(path: Path, value: Any) {
        Files.writeString(path, writer.writeValueAsString(value) + "\n")
    }

    const val LEGACY_FILE = "legacy.json"
    const val MUSICBRAINZ_FILE = "musicbrainz-genres.json"
    const val WIKIDATA_FILE = "wikidata-relations.json"
    const val MUSICBRAINZ_RELATIONS_FILE = "musicbrainz-relations.json"
    const val WIKIPEDIA_FILE = "wikipedia-infoboxes.json"
    const val OVERRIDES_FILE = "overrides.json"
    const val REPORT_FILE = "report.json"
    const val DRAFT_FILE = "draft-taxonomy.json"
}
