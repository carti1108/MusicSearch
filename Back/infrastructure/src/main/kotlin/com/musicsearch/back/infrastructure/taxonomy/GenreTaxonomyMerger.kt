package com.musicsearch.back.infrastructure.taxonomy

import com.musicsearch.back.domain.recommendation.GenreId
import com.musicsearch.back.infrastructure.table.GenreTaxonomyTable
import com.musicsearch.back.infrastructure.table.GenreTaxonomyTable.Relation
import com.musicsearch.back.infrastructure.taxonomy.WikidataGenreLink.Kind
import java.util.Locale

/** 병합 결과. [table]에는 대분류가 정해진 장르만 들어 있다 */
data class GenreTaxonomyMerge(val table: GenreTaxonomyTable, val report: GenreTaxonomyReport)

/** 병합 집계 (ADR-0021). 장르 목록은 이름 순 */
data class GenreTaxonomyReport(
    val total: Int,
    val bySource: Map<String, Int>,
    val byCategory: Map<String, Int>,
    val legacyMatchedMusicBrainz: Int,
    val legacyOnly: List<String>,
    val aliasCount: Int,
    val withParent: Int,
    val isolated: List<String>,
    val uncategorized: List<String>,
    val droppedCycleLinks: List<String>,
    val unresolvedReferences: List<String>,
    val excluded: List<String> = emptyList(),
    val merged: Map<String, String> = emptyMap(),
)

/**
 * 기존 사전 + MusicBrainz 장르 + Wikidata 관계 + 보정 파일을 장르 사전 하나로 합친다 (ADR-0021, REC-001 3절 장르 사전).
 *
 * - 장르: 기존 이름은 그대로 둔다. MusicBrainz 이름이 같은 id면 같은 장르, 철자만 다르면(기호·공백 무시) 기존 장르의 별칭이다.
 *   보정 파일 `merged`에 적힌 기존 장르는 같은 뜻의 장르에 합쳐 그 장르의 별칭이 된다.
 * - 상위 장르(속한 장르 + 뿌리 장르): MusicBrainz 하위 장르·융합 → Wikipedia 정보 상자 → 기존 →
 *   Wikidata P279(아직 상위 장르가 없을 때만) → 보정 순으로 붙이고, 순환이 생기는 연결은 버린다.
 *   Wikidata에서 온 상위 장르가 다른 상위 장르를 거쳐 닿는 먼 조상이면 지운다 (ADR-0022).
 * - 속한 장르: MusicBrainz `subgenre`, Wikipedia `subgenres`. Wikipedia `derivatives`는 뿌리로만 잇는다.
 * - 관련 장르: MusicBrainz 영향 + Wikipedia 융합 장르 + 기존 + Wikidata P737 + 보정.
 * - 대분류: 보정 → 기존 → 속한 장르들의 대분류 중 가장 많은 것 → (속한 장르가 없으면) 상위 장르들의 대분류 중 가장 많은 것.
 *   같으면 이름 순, 못 정하면 미배정.
 * - 출처: 기존이면 `legacy`, 보정이 있으면 `ai`, MusicBrainz 관계가 있으면 `musicbrainz`, Wikipedia 연결이 있으면 `wikipedia`,
 *   Wikidata 연결이 있으면 `wikidata`, 그 밖은 `musicbrainz`.
 *
 * 보정 파일 `mergedCategories`에 적힌 기존 대분류는 목록에서 빠지고 그 장르들은 대상 대분류로 옮긴다.
 *
 * 보정 파일이 사전에 없는 장르나 대분류를 가리키면 [IllegalStateException].
 */
object GenreTaxonomyMerger {

    fun merge(sources: GenreTaxonomySources): GenreTaxonomyMerge {
        val input = sources.copy(legacy = mergeCategories(sources.legacy, sources.overrides.mergedCategories))
        val excluded = resolveExcluded(input)
        val dictionary = Dictionary.from(input.legacy, input.musicBrainz.filter { it.name.trim().lowercase(Locale.ROOT) !in excluded })
            .merging(input.overrides.merged)
        val categoryList = (input.legacy.categories + input.overrides.categories).distinct()
        val overrides = resolveOverrides(input.overrides, dictionary, categoryList.toSet())
        val links = Links(dictionary)
        links.addMusicBrainz(input.musicBrainzRelations)
        links.addWikipedia(input.wikipedia)
        links.addLegacy(input.legacy)
        links.addWikidata(input.wikidata)
        links.addOverrides(overrides)
        links.keepNearestParents()

        val categories = links.resolveCategories(dictionary.ids) { id -> overrides[id]?.category ?: dictionary.legacyCategory[id] }
        val categorized = categories.filterValues { it != null }.mapValues { it.value!! }
        val sources = categorized.keys.associateWith { id ->
            when {
                id in dictionary.legacyCategory -> "legacy"
                id in overrides -> "ai"
                id in links.musicBrainzChildren -> "musicbrainz"
                id in links.wikipediaChildren -> "wikipedia"
                id in links.wikidataChildren -> "wikidata"
                else -> "musicbrainz"
            }
        }
        val table = buildTable(input.legacy, dictionary, links, categorized, sources).copy(categories = categoryList)
        val report = report(dictionary, links, categorized, sources, categories)
            .copy(excluded = excluded.sorted(), merged = input.overrides.merged.toSortedMap())
        return GenreTaxonomyMerge(table, report)
    }

    /** 없앨 대분류를 목록에서 빼고 그 장르들을 대상 대분류로 옮긴다. 없는 대분류를 가리키면 [IllegalStateException] */
    private fun mergeCategories(legacy: GenreTaxonomyTable, mergedCategories: Map<String, String>): GenreTaxonomyTable {
        if (mergedCategories.isEmpty()) return legacy
        val remaining = legacy.categories - mergedCategories.keys
        mergedCategories.forEach { (source, target) ->
            check(source in legacy.categories) { "overrides: 기존 대분류만 합칠 수 있음 $source" }
            check(target in remaining) { "overrides: 합칠 대상 대분류가 없음 $target ($source)" }
        }
        return legacy.copy(
            categories = remaining,
            genreToCategory = legacy.genreToCategory.mapValues { (_, category) -> mergedCategories[category] ?: category },
        )
    }

    /** 뺄 장르는 MusicBrainz에만 있는 장르여야 한다. 기존 사전 장르나 없는 이름이면 [IllegalStateException] */
    private fun resolveExcluded(input: GenreTaxonomySources): Set<String> {
        val musicBrainzNames = input.musicBrainz.map { it.name.trim().lowercase(Locale.ROOT) }.toSet()
        val legacyIds = input.legacy.genreToCategory.keys.map(GenreId::of).toSet()
        return input.overrides.excluded.map { it.trim().lowercase(Locale.ROOT) }.onEach { name ->
            check(name in musicBrainzNames) { "overrides: MusicBrainz에 없는 제외 장르 $name" }
            check(GenreId.of(name) !in legacyIds) { "overrides: 기존 사전 장르는 뺄 수 없음 $name" }
        }.toSet()
    }

    private fun resolveOverrides(
        overrides: GenreTaxonomyOverrides,
        dictionary: Dictionary,
        categories: Set<String>,
    ): Map<String, ResolvedOverride> = overrides.genres.entries.associate { (name, value) ->
        val id = checkNotNull(dictionary.resolve(name)) { "overrides: 사전에 없는 장르 $name" }
        value.category?.let { check(it in categories) { "overrides: 없는 대분류 $it ($name)" } }
        fun refs(names: List<String>) = names.map { checkNotNull(dictionary.resolve(it)) { "overrides: 사전에 없는 장르 $it ($name)" } }
        id to ResolvedOverride(value.category, refs(value.parents), refs(value.related))
    }

    private fun buildTable(
        legacy: GenreTaxonomyTable,
        dictionary: Dictionary,
        links: Links,
        categorized: Map<String, String>,
        sources: Map<String, String>,
    ): GenreTaxonomyTable {
        val name = dictionary.primaryName
        val legacyNames = legacy.genreToCategory.keys.filter { GenreId.of(it) in categorized }.associateWith { categorized.getValue(GenreId.of(it)) }
        val newNames = categorized.filterKeys { it !in dictionary.legacyCategory }.mapKeys { name.getValue(it.key) }
        val relations = categorized.keys.mapNotNull { id ->
            val parents = links.parentsOf(id).filter { it in categorized }.map(name::getValue)
            val related = links.relatedOf(id).filter { it in categorized }.map(name::getValue)
            if (parents.isEmpty() && related.isEmpty()) null else name.getValue(id) to Relation(parents, related)
        }.toMap()
        val aliases = dictionary.aliases.filterKeys { it in categorized }.filterValues { it.isNotEmpty() }
            .entries.associate { (id, names) -> name.getValue(id) to names.sorted() }
        return GenreTaxonomyTable(
            categories = legacy.categories,
            genreToCategory = legacyNames + newNames,
            relations = relations,
            aliases = aliases,
            sources = sources.mapKeys { name.getValue(it.key) },
        )
    }

    private fun report(
        dictionary: Dictionary,
        links: Links,
        categorized: Map<String, String>,
        sources: Map<String, String>,
        categories: Map<String, String?>,
    ): GenreTaxonomyReport {
        val name = dictionary.primaryName
        val referenced = categorized.keys.flatMap { links.parentsOf(it) + links.relatedOf(it) }.toSet()
        return GenreTaxonomyReport(
            total = categorized.size,
            bySource = sources.values.groupingBy { it }.eachCount().toSortedMap(),
            byCategory = categorized.values.groupingBy { it }.eachCount().toSortedMap(),
            legacyMatchedMusicBrainz = dictionary.legacyMatched.size,
            legacyOnly = dictionary.legacyCategory.keys.filter { it !in dictionary.legacyMatched }.map(name::getValue).sorted(),
            aliasCount = dictionary.aliases.values.sumOf { it.size },
            withParent = categorized.keys.count { links.parentsOf(it).isNotEmpty() },
            isolated = categorized.keys
                .filter { links.parentsOf(it).isEmpty() && links.relatedOf(it).isEmpty() && it !in referenced }
                .map(name::getValue).sorted(),
            uncategorized = categories.filterValues { it == null }.keys.map(name::getValue).sorted(),
            droppedCycleLinks = links.droppedCycles.toList(),
            unresolvedReferences = links.unresolved.toList(),
        )
    }

    private const val MB_SUBGENRE = "subgenre"
    private const val MB_FUSION = "fusion of"
    private const val MB_INFLUENCE = "influenced by"

    private data class ResolvedOverride(val category: String?, val parents: List<String>, val related: List<String>)

    /** 장르 목록과 이름 풀이. id는 [GenreId] 규칙 */
    private class Dictionary(
        val primaryName: Map<String, String>,
        val legacyCategory: Map<String, String>,
        val aliases: Map<String, Set<String>>,
        val mbidToId: Map<String, String>,
        val legacyMatched: Set<String>,
        private val byAliasKey: Map<String, String>,
    ) {
        val ids: List<String> = primaryName.keys.sorted()

        fun resolve(name: String): String? = GenreId.of(name).takeIf { it in primaryName } ?: byAliasKey[aliasKey(name)]

        /**
         * 기존 장르를 같은 뜻의 장르에 합친다. 합친 장르의 이름·별칭은 대상 장르의 별칭이 되고, 그 이름으로 찾으면 대상 장르가 나온다.
         * 합칠 장르가 기존 사전 장르가 아니거나, 대상이 사전에 없거나, 대상도 합쳐지는 장르면 [IllegalStateException]
         */
        fun merging(merged: Map<String, String>): Dictionary {
            if (merged.isEmpty()) return this
            val moves = merged.entries.associate { (source, target) ->
                val from = GenreId.of(source)
                check(from in legacyCategory) { "overrides: 기존 사전 장르만 합칠 수 있음 $source" }
                val to = checkNotNull(resolve(target)) { "overrides: 사전에 없는 합칠 대상 $target ($source)" }
                from to to
            }
            moves.forEach { (from, to) -> check(to != from && to !in moves) { "overrides: 합칠 대상도 합쳐지는 장르 ${primaryName[to]}" } }
            val movedAliases = moves.entries.groupBy({ it.value }) { (from, _) -> aliases[from].orEmpty() + primaryName.getValue(from) }
                .mapValues { (_, names) -> names.flatten().toSet() }
            return Dictionary(
                primaryName = primaryName - moves.keys,
                legacyCategory = legacyCategory - moves.keys,
                aliases = (aliases - moves.keys) + movedAliases.mapValues { (to, names) -> aliases[to].orEmpty() + names },
                mbidToId = mbidToId.mapValues { (_, id) -> moves[id] ?: id },
                legacyMatched = legacyMatched - moves.keys,
                byAliasKey = byAliasKey.mapValues { (_, id) -> moves[id] ?: id },
            )
        }

        companion object {
            private val nonWord = Regex("[^\\p{L}\\p{N}]")

            fun aliasKey(name: String) = name.lowercase(Locale.ROOT).replace("&", "and").replace(nonWord, "")

            fun from(legacy: GenreTaxonomyTable, musicBrainz: List<MusicBrainzGenre>): Dictionary {
                val primary = linkedMapOf<String, String>()
                val legacyCategory = linkedMapOf<String, String>()
                val byAliasKey = linkedMapOf<String, String>()
                legacy.genreToCategory.forEach { (name, category) ->
                    val id = GenreId.of(name)
                    if (id !in primary) {
                        primary[id] = name.trim().lowercase(Locale.ROOT)
                        legacyCategory[id] = category
                    }
                    byAliasKey.putIfAbsent(aliasKey(name), id)
                }
                val aliases = mutableMapOf<String, MutableSet<String>>()
                val mbidToId = mutableMapOf<String, String>()
                val legacyMatched = mutableSetOf<String>()
                musicBrainz.sortedBy { it.name }.forEach { genre ->
                    val exact = GenreId.of(genre.name).takeIf { it in primary }
                    val id = exact ?: byAliasKey[aliasKey(genre.name)]?.also { aliases.getOrPut(it) { sortedSetOf() } += genre.name }
                        ?: GenreId.of(genre.name).also {
                            primary[it] = genre.name
                            byAliasKey.putIfAbsent(aliasKey(genre.name), it)
                        }
                    mbidToId[genre.id] = id
                    if (id in legacyCategory) legacyMatched += id
                }
                return Dictionary(primary, legacyCategory, aliases, mbidToId, legacyMatched, byAliasKey)
            }
        }
    }

    /** 상위·관련 장르 연결. 상위 장르는 순환이 생기지 않게 붙인다 */
    private class Links(private val dictionary: Dictionary) {
        private val parents = mutableMapOf<String, LinkedHashSet<String>>()
        private val related = mutableMapOf<String, LinkedHashSet<String>>()
        val wikidataChildren = mutableSetOf<String>()
        val musicBrainzChildren = mutableSetOf<String>()
        val wikipediaChildren = mutableSetOf<String>()
        private val belongsTo = mutableMapOf<String, LinkedHashSet<String>>()
        val droppedCycles = mutableListOf<String>()
        val unresolved = mutableListOf<String>()

        fun parentsOf(id: String): Set<String> = parents[id].orEmpty()
        fun relatedOf(id: String): Set<String> = related[id].orEmpty()

        fun addLegacy(legacy: GenreTaxonomyTable) = legacy.relations.forEach { (name, relation) ->
            val child = dictionary.resolve(name) ?: return@forEach run { unresolved += name }
            relation.parentIds.forEach { ref -> dictionary.resolve(ref)?.let { addParent(child, it) } ?: run { unresolved += "$name → $ref" } }
            relation.relatedIds.forEach { ref -> dictionary.resolve(ref)?.let { addRelated(child, it) } ?: run { unresolved += "$name → $ref" } }
        }

        /** `subgenre`: 앞이 상위 장르, `fusion of`: 뒤가 구성(상위) 장르, `influenced by`: 관련 장르 */
        fun addMusicBrainz(relations: List<MusicBrainzGenreRelation>) = relations
            .mapNotNull { r ->
                val from = dictionary.mbidToId[r.fromMbid] ?: return@mapNotNull null
                val to = dictionary.mbidToId[r.toMbid] ?: return@mapNotNull null
                Triple(from, to, r.type)
            }
            .distinct()
            .sortedWith(compareBy({ dictionary.primaryName.getValue(it.first) }, { dictionary.primaryName.getValue(it.second) }, { it.third }))
            .forEach { (from, to, type) ->
                val child = when (type) {
                    MB_SUBGENRE -> to.takeIf { addParent(to, from, belongs = true) }
                    MB_FUSION -> from.takeIf { addParent(from, to) }
                    MB_INFLUENCE -> from.takeIf { addRelated(from, to) }
                    else -> null
                }
                child?.let { musicBrainzChildren += it }
            }

        /**
         * `origins`는 이 장르의 뿌리, `subgenres`는 이 장르에 속함, `derivatives`는 이 장르를 뿌리로 가짐,
         * `fusions`는 링크가 부정확해(예: drill 문서의 "Jersey club" = jersey drill) 관련 장르로만 잇는다.
         */
        fun addWikipedia(genres: List<WikipediaGenreLinks>) = genres
            .mapNotNull { g -> dictionary.mbidToId[g.mbid]?.let { it to g } }
            .sortedBy { dictionary.primaryName.getValue(it.first) }
            .forEach { (id, g) ->
                fun ids(mbids: List<String>) = mbids.mapNotNull(dictionary.mbidToId::get)
                ids(g.origins).forEach { if (addParent(id, it)) wikipediaChildren += id }
                ids(g.subgenres).forEach { if (addParent(it, id, belongs = true)) wikipediaChildren += it }
                ids(g.derivatives).forEach { if (addParent(it, id)) wikipediaChildren += it }
                ids(g.fusions).forEach { if (addRelated(id, it)) wikipediaChildren += id }
            }

        /** Wikidata P279에서 온 상위 연결. 먼 조상 정리는 이 연결에만 한다 */
        private val wikidataParents = mutableSetOf<Pair<String, String>>()

        private var parentAddedBeforeWikidata: Set<String> = emptySet()

        fun addWikidata(links: List<WikidataGenreLink>) = links
            .also { parentAddedBeforeWikidata = parents.filterValues { it.isNotEmpty() }.keys.toSet() }
            .mapNotNull { link ->
                val from = dictionary.mbidToId[link.fromMbid] ?: return@mapNotNull null
                val to = dictionary.mbidToId[link.toMbid] ?: return@mapNotNull null
                Triple(from, to, link.kind)
            }
            .distinct()
            .sortedWith(compareBy({ dictionary.primaryName.getValue(it.first) }, { dictionary.primaryName.getValue(it.second) }, { it.third }))
            .forEach { (from, to, kind) ->
                val added = when {
                    kind == Kind.INFLUENCE -> addRelated(from, to)
                    from in parentAddedBeforeWikidata -> false
                    else -> addParent(from, to).also { if (it) wikidataParents += from to to }
                }
                if (added) wikidataChildren += from
            }

        fun addOverrides(overrides: Map<String, ResolvedOverride>) = overrides.entries
            .sortedBy { dictionary.primaryName.getValue(it.key) }
            .forEach { (id, value) ->
                value.parents.forEach { addParent(id, it) }
                value.related.forEach { addRelated(id, it) }
            }

        /**
         * Wikidata에서 온 상위 장르가 다른 상위 장르의 조상이기도 하면 지운다 (먼 조상 정리).
         * MusicBrainz·Wikipedia·기존·보정 연결은 편집자가 직접 적은 뿌리라 남긴다 (ADR-0022).
         */
        fun keepNearestParents() {
            parents.keys.toList().forEach { child ->
                val own = parents.getValue(child)
                val nearest = own.filterTo(linkedSetOf()) { p ->
                    (child to p) !in wikidataParents || own.none { q -> q != p && reaches(q, p) }
                }
                parents[child] = nearest
            }
        }

        /**
         * 장르마다 대분류를 정한다. `known`(보정·기존)이 없으면 속한 장르들의 대분류, 속한 장르가 없거나 모두 미배정이면
         * 상위 장르들의 대분류 중 가장 많은 것(같으면 이름 순). 상위 장르는 순환이 없어 재귀가 끝난다.
         */
        fun resolveCategories(ids: List<String>, known: (String) -> String?): Map<String, String?> {
            val memo = mutableMapOf<String, String?>()
            fun majority(candidates: Collection<String?>) = candidates.filterNotNull().groupingBy { it }.eachCount()
                .entries.sortedWith(compareBy({ -it.value }, { it.key })).firstOrNull()?.key
            fun resolve(id: String): String? = memo.getOrPut(id) {
                known(id) ?: majority(belongsTo[id].orEmpty().map(::resolve)) ?: majority(parentsOf(id).map(::resolve))
            }
            return ids.associateWith(::resolve)
        }

        private fun addParent(child: String, parent: String, belongs: Boolean = false): Boolean {
            if (child == parent) return false
            if (parent in parentsOf(child)) {
                if (belongs) belongsTo.getOrPut(child) { linkedSetOf() } += parent
                return false
            }
            if (reaches(parent, child)) {
                droppedCycles += "${dictionary.primaryName.getValue(child)} → ${dictionary.primaryName.getValue(parent)}"
                return false
            }
            parents.getOrPut(child) { linkedSetOf() } += parent
            if (belongs) belongsTo.getOrPut(child) { linkedSetOf() } += parent
            return true
        }

        private fun addRelated(a: String, b: String): Boolean {
            if (a == b) return false
            return related.getOrPut(a) { linkedSetOf() }.add(b)
        }

        private fun reaches(from: String, target: String): Boolean {
            val seen = mutableSetOf<String>()
            val stack = ArrayDeque(listOf(from))
            while (stack.isNotEmpty()) {
                val id = stack.removeLast()
                if (id == target) return true
                if (seen.add(id)) stack.addAll(parentsOf(id))
            }
            return false
        }
    }
}
