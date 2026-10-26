package com.musicsearch.back.infrastructure.table

import com.musicsearch.back.domain.catalog.GenreOverrides
import com.musicsearch.back.domain.recommendation.TrackKey
import java.util.Locale

/** `track-genres.json`: `"곡명|아티스트"` → 장르 목록. 사용자가 직접 채운다 */
data class TrackGenresTable(val tracks: Map<String, List<String>> = emptyMap())

/**
 * 장르 직접 지정 (REC-001 3절). 파일의 키는 아무 표기로 써도 정규화 키로 맞춘다(`Get Lucky (feat. X)|DAFT PUNK`도 됨).
 * 키에 `|`가 없거나 장르가 비어 있으면 기동 실패.
 */
class FileGenreOverrides(table: TrackGenresTable) : GenreOverrides {
    private val byKey: Map<String, Set<String>> = table.tracks.entries.associate { (key, genres) ->
        val parts = key.split(SEPARATOR, limit = 2)
        check(parts.size == 2 && parts.all { it.isNotBlank() }) { "track-genres: 키는 곡명|아티스트 형식이어야 함: $key" }
        val normalized = genres.map { it.trim().lowercase(Locale.ROOT) }.filter { it.isNotEmpty() }.toSet()
        check(normalized.isNotEmpty()) { "track-genres: 장르가 비어 있음: $key" }
        TrackKey.of(parts[0], parts[1]) to normalized
    }

    override fun genresOf(title: String, artist: String): Set<String> = byKey[TrackKey.of(title, artist)].orEmpty()

    private companion object {
        const val SEPARATOR = "|"
    }
}
