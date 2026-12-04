package com.musicsearch.back.infrastructure.table

import com.musicsearch.back.domain.catalog.GenreOverride
import com.musicsearch.back.domain.catalog.GenreOverrides
import com.musicsearch.back.domain.recommendation.TrackKey
import java.util.Locale

/** `track-genres.json`: `"곡명|아티스트"` → 장르 목록. 사용자가 직접 채운다 */
data class TrackGenresTable(val tracks: Map<String, List<String>> = emptyMap())

/**
 * 장르 직접 지정 (REC-001 3절). 파일의 키는 아무 표기로 써도 정규화 키로 맞춘다(`Get Lucky (feat. X)|DAFT PUNK`도 됨).
 * 카탈로그에 없는 곡이면 새 곡으로 추가되므로, 키에 적은 곡명·아티스트 표기가 그대로 곡 정보가 된다.
 * 키에 `|`가 없거나 장르가 비어 있으면 기동 실패.
 */
class FileGenreOverrides(table: TrackGenresTable) : GenreOverrides {
    private val entries: List<GenreOverride> = table.tracks.entries.map { (key, genres) ->
        val parts = key.split(SEPARATOR, limit = 2)
        check(parts.size == 2 && parts.all { it.isNotBlank() }) { "track-genres: 키는 곡명|아티스트 형식이어야 함: $key" }
        val normalized = genres.map { it.trim().lowercase(Locale.ROOT) }.filter { it.isNotEmpty() }.toSet()
        check(normalized.isNotEmpty()) { "track-genres: 장르가 비어 있음: $key" }
        GenreOverride(parts[0].trim(), parts[1].trim(), normalized)
    }

    private val byKey: Map<String, Set<String>> = entries.associate { TrackKey.of(it.title, it.artist) to it.genres }

    override fun genresOf(title: String, artist: String): Set<String> = byKey[TrackKey.of(title, artist)].orEmpty()

    override fun all(): List<GenreOverride> = entries

    private companion object {
        const val SEPARATOR = "|"
    }
}
