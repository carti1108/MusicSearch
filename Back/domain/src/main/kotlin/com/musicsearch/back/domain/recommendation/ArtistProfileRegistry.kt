package com.musicsearch.back.domain.recommendation

/**
 * 가수 사전의 한 가수 (REC-001 3절 가수 사전, ADR-0012).
 *
 * @property store iTunes 검색 스토어 (`us`, `jp`)
 * @property genres 이 가수 곡의 기본 세부장르. 곡마다 다르면 장르 직접 지정 표로 덮어쓴다
 * @property vibes 사운드 결 태그 (`vibe:*`)
 * @property related 결이 이어지는 가수 이름(사전에 있는 이름 또는 별칭)
 */
data class ArtistProfile(
    val name: String,
    val aliases: Set<String> = emptySet(),
    val store: String = "us",
    val genres: Set<String> = emptySet(),
    val vibes: Set<String> = emptySet(),
    val related: Set<String> = emptySet(),
) {
    /** 이름과 별칭의 정규화 키 */
    val keys: Set<String> get() = (aliases + name).map(TrackKey::ofArtist).toSet()
}

/**
 * 가수 사전 조회와 가수 연결망 점수 (REC-001-E, REC-001-F).
 *
 * 이름·별칭은 정규화 키([TrackKey.ofArtist])로 찾는다. 만들 때 사전을 검증하고, 어기면 [IllegalStateException]이다:
 * 스토어는 [STORES] 중 하나, 이름·별칭 키 중복 없음, `related`는 사전에 있는 가수.
 */
class ArtistProfileRegistry(val profiles: List<ArtistProfile>) {
    private val byKey: Map<String, ArtistProfile>
    private val relatedOf: Map<ArtistProfile, Set<ArtistProfile>>
    private val linked: Map<ArtistProfile, Set<ArtistProfile>>

    init {
        val badStores = profiles.filter { it.store !in STORES }.map { "${it.name}(${it.store})" }
        check(badStores.isEmpty()) { "가수 사전: 스토어는 $STORES 중 하나 $badStores" }
        val owners = profiles.flatMap { p -> p.keys.map { it to p } }.groupBy({ it.first }, { it.second.name })
        val duplicated = owners.filterValues { it.size > 1 }
        check(duplicated.isEmpty()) { "가수 사전: 이름·별칭 중복 $duplicated" }
        byKey = profiles.flatMap { p -> p.keys.map { it to p } }.toMap()

        val unknown = profiles.flatMap { p -> p.related.filter { TrackKey.ofArtist(it) !in byKey }.map { "${p.name} → $it" } }
        check(unknown.isEmpty()) { "가수 사전: related에 사전에 없는 가수 $unknown" }
        relatedOf = profiles.associateWith { p -> p.related.map { byKey.getValue(TrackKey.ofArtist(it)) }.toSet() - p }

        // 직접 연결은 한쪽만 적어도 양쪽으로 본다
        val both = profiles.associateWith { mutableSetOf<ArtistProfile>() }
        relatedOf.forEach { (p, others) -> others.forEach { o -> both.getValue(p) += o; both.getValue(o) += p } }
        linked = both
    }

    fun findByArtist(artist: String): ArtistProfile? = byKey[TrackKey.ofArtist(artist)]

    /** `related`로 직접 이어진 가수 (한쪽만 적어도 양쪽). 자기 자신은 없다 */
    fun linkedOf(profile: ArtistProfile): Set<ArtistProfile> = linked[profile].orEmpty()

    /**
     * 시드 가수 기준으로 점수가 0보다 큰 가수의 정규화 키(이름·별칭 모두) → 연결망 점수.
     * 같은 가수 [SAME_ARTIST], 직접 연결 [DIRECT], 서로의 `related`에 같은 가수가 있으면 [SHARED]. 시드가 사전에 없으면 빈 맵.
     * 요청마다 한 번 만들어 후보 곡마다 조회한다.
     */
    fun relationScores(seedArtist: String): Map<String, Double> {
        val seed = findByArtist(seedArtist) ?: return emptyMap()
        val seedRelated = relatedOf.getValue(seed)
        val scores = mutableMapOf<ArtistProfile, Double>()
        profiles.forEach { p -> if (relatedOf.getValue(p).any(seedRelated::contains)) scores[p] = SHARED }
        linked.getValue(seed).forEach { scores[it] = DIRECT }
        scores[seed] = SAME_ARTIST
        return scores.flatMap { (p, score) -> p.keys.map { it to score } }.toMap()
    }

    companion object {
        // iTunes Search kr 스토어는 곡 검색이 0건이라 한국 가수도 us에서 찾는다 (2026-10-27 확인)
        val STORES = setOf("us", "jp")
        const val DIRECT = 1.0
        const val SAME_ARTIST = 0.5
        const val SHARED = 0.4
    }
}
