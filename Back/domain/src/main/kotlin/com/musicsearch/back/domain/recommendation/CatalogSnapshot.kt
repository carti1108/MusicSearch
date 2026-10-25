package com.musicsearch.back.domain.recommendation

/**
 * 카탈로그의 불변 메모리 스냅샷 (REC-001 3절). 벡터는 생성 시 한 번만 계산하고, 요청마다 DB를 읽지 않는다.
 */
class CatalogSnapshot(tracks: List<CatalogTrack>, vectorizer: TrackVectorizer) {

    data class Entry(val track: CatalogTrack, val genreVector: SparseVector, val moodVector: SparseVector)

    val entries: List<Entry> = tracks.map {
        Entry(it, vectorizer.genreVector(it.genres), vectorizer.moodVector(it.genres))
    }

    private val byKey: Map<String, Entry> = entries.associateBy { it.track.key }

    private val byArtistKey: Map<String, List<Entry>> = entries.groupBy { it.track.artistKey }

    val isEmpty: Boolean get() = entries.isEmpty()

    fun findByKey(key: String): Entry? = byKey[key]

    fun findByArtistKey(artistKey: String): List<Entry> = byArtistKey[artistKey].orEmpty()
}
