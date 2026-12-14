package com.musicsearch.back.infrastructure.table

import com.fasterxml.jackson.annotation.JsonPropertyOrder
import com.musicsearch.back.domain.recommendation.GenreLayout
import java.security.MessageDigest

/**
 * `genre-layout.json`: 세부장르 id → `[x, y]` (−1~1). 장르 사전을 만들 때 가져오기 도구가 쓴다 (REC-001-B, ADR-0023).
 *
 * `inputHash`는 좌표를 계산할 때 쓴 장르 사전·가수 사전 파일의 해시다([inputHash]).
 * 좌표가 두 개가 아니거나 −1~1을 벗어나거나, 해시가 현재 파일과 다르면 [IllegalStateException]이라 서버 기동이 실패한다.
 */
@JsonPropertyOrder("inputHash", "coordinates")
data class GenreLayoutTable(
    val coordinates: Map<String, List<Double>> = emptyMap(),
    val inputHash: String = "",
) {

    /** [expectedInputHash]가 있으면 적힌 해시와 같아야 한다. 다르면 장르 사전이나 가수 사전을 바꾼 뒤 좌표를 다시 만들지 않은 것이다 */
    fun toGenreLayout(expectedInputHash: String? = null): GenreLayout {
        if (expectedInputHash != null) {
            check(inputHash == expectedInputHash) {
                "genre-layout: 장르 사전·가수 사전이 좌표를 만든 뒤 바뀜. buildGenreLayout을 다시 실행한다"
            }
        }
        return GenreLayout(
            coordinates.mapValues { (id, point) ->
                check(point.size == 2) { "genre-layout: 좌표는 [x, y] 두 개여야 함 ($id)" }
                check(point.all { it.isFinite() && it in -1.0..1.0 }) { "genre-layout: 좌표가 -1~1 밖 ($id $point)" }
                point[0] to point[1]
            },
        )
    }

    companion object {
        fun from(layout: GenreLayout, inputHash: String = "") = GenreLayoutTable(
            inputHash = inputHash,
            coordinates = layout.coordinates.toSortedMap().mapValues { (_, point) -> listOf(point.first, point.second) },
        )

        /** 장르 사전·가수 사전 파일 내용의 SHA-256 해시(16진수). 파일마다 해시한 뒤 이어 붙여 다시 해시한다 */
        fun inputHash(taxonomy: ByteArray, seedArtists: ByteArray): String =
            sha256(sha256(taxonomy) + sha256(seedArtists)).joinToString("") { "%02x".format(it) }

        private fun sha256(bytes: ByteArray): ByteArray = MessageDigest.getInstance("SHA-256").digest(bytes)
    }
}
