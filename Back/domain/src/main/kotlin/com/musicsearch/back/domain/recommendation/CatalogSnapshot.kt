package com.musicsearch.back.domain.recommendation

/**
 * 카탈로그의 불변 메모리 스냅샷 (REC-001 3절). 벡터는 생성 시 한 번만 계산하고, 요청마다 DB를 읽지 않는다.
 */
class CatalogSnapshot(tracks: List<CatalogTrack>, vectorizer: TrackVectorizer) {

    data class Entry(val track: CatalogTrack, val genreVector: SparseVector)

    val entries: List<Entry> = tracks.map { Entry(it, vectorizer.genreVector(it.genres)) }

    private val byKey: Map<String, List<Entry>> = entries.groupBy { it.track.key }

    private val byArtistKey: Map<String, List<Entry>> = entries.groupBy { it.track.artistKey }

    // 앨범 제목+가수의 정규화 키. 앨범을 모르는 곡은 넣지 않는다 (REC-001-E ①)
    private val byAlbumKey: Map<String, List<Entry>> = entries
        .filter { it.track.albumTitle != null }
        .groupBy { TrackKey.of(it.track.albumTitle!!, it.track.artist) }

    val isEmpty: Boolean get() = entries.isEmpty()

    /** 같은 키의 곡이 여럿이면(ISRC가 다른 리마스터 등) 첫 곡 */
    fun findByKey(key: String): Entry? = byKey[key]?.firstOrNull()

    fun findAllByKey(key: String): List<Entry> = byKey[key].orEmpty()

    fun findByArtistKey(artistKey: String): List<Entry> = byArtistKey[artistKey].orEmpty()

    fun findAllByAlbumKey(albumKey: String): List<Entry> = byAlbumKey[albumKey].orEmpty()
}
