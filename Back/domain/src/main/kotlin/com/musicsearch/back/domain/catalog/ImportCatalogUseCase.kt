package com.musicsearch.back.domain.catalog

import com.musicsearch.back.domain.recommendation.CatalogTrack
import com.musicsearch.back.domain.recommendation.TrackKey
import java.time.Clock
import java.util.Locale

/**
 * 원본(덤프)에서 선택 기준에 맞는 곡만 카탈로그로 옮긴다 (REC-001 3절, ADR-0011).
 *
 * 원본 형식·선택 기준·저장소는 모두 포트라 이 클래스는 Discogs도 SQLite도 모른다.
 * 같은 곡(정규화 키)은 장르를 합치고 가장 이른 발매일을 남긴다. 이미 있는 곡의 ID·ISRC·인기도는 그대로 둔다.
 */
class ImportCatalogUseCase(
    private val selection: ImportSelection,
    private val catalog: TrackCatalog,
    private val reloader: CatalogSnapshotReloader,
    private val clock: Clock,
) {

    data class ImportReport(val releasesRead: Int, val releasesSelected: Int, val added: Int, val updated: Int)

    /** @param limit 앞에서부터 읽을 발매 수(빠른 확인 모드). null이면 끝까지 */
    fun execute(source: CatalogImportSource, limit: Int? = null): ImportReport {
        val existing = catalog.loadAll()
        val existingIds = existing.map { it.id }.toSet()
        val byId = existing.associateBy { it.id }.toMutableMap()
        val idByKey = existing.associate { it.key to it.id }.toMutableMap()
        val changed = linkedSetOf<String>()
        var read = 0
        var selected = 0

        source.forEachRelease(limit) { release ->
            read++
            val genres = release.genres.map { it.trim().lowercase(Locale.ROOT) }.filter { it.isNotEmpty() }.toSet()
            var picked = false
            for (track in release.tracks) {
                val sourceArtist = track.artists.ifEmpty { release.artists }.firstOrNull() ?: continue
                val artist = sourceArtist.name.trim()
                if (track.title.isBlank() || artist.isBlank() || !selection.accepts(sourceArtist, release)) continue
                picked = true
                val key = TrackKey.of(track.title, artist)
                val id = idByKey.getOrPut(key) { "key:$key" }
                byId[id] = byId[id]?.merge(genres, release.releaseDate) ?: newTrack(id, track.title, artist, genres, release.releaseDate)
                changed += id
            }
            if (picked) selected++
        }

        changed.map(byId::getValue).chunked(BATCH_SIZE).forEach(catalog::upsert)
        catalog.markRefreshed(clock.instant())
        reloader.reload()
        val added = changed.count { it !in existingIds }
        return ImportReport(read, selected, added, changed.size - added)
    }

    private fun CatalogTrack.merge(genres: Set<String>, releaseDate: String?) = copy(
        genres = this.genres + genres,
        releaseDate = listOfNotNull(this.releaseDate, releaseDate).minOrNull(),
    )

    private fun newTrack(id: String, title: String, artist: String, genres: Set<String>, releaseDate: String?) = CatalogTrack(
        id = id,
        title = title.trim(),
        artist = artist,
        isrc = null,
        mbid = null,
        releaseDate = releaseDate,
        genres = genres,
        popularity = 0.0,
    )

    private companion object {
        const val BATCH_SIZE = 1_000
    }
}
