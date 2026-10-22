package com.musicsearch.back.infrastructure.lastfm

import com.musicsearch.back.domain.track.Track
import java.util.UUID

/** Last.fm에서 받은 곡을 앱에 내려줄 형태로 정제한다 (WTR-010) */
internal object LastFmTrackNormalizer {

    private const val DUMMY_IMAGE_HASH = "2a96cbd8b46e442fc41c2b86b821562f"
    private const val PREFERRED_IMAGE_SIZE = "extralarge"

    /** 제목이나 가수가 빈 곡은 빼고, 같은 "가수|제목"은 첫 번째만 남긴다 (순서 보존, 부족분은 채우지 않음) */
    fun normalize(items: List<LastFmTopTracksResponse.TrackItem>): List<Track> {
        val seen = mutableSetOf<String>()
        return items.mapNotNull { item ->
            val title = item.name?.trim().orEmpty()
            val artist = item.artist?.name?.trim().orEmpty()
            if (title.isEmpty() || artist.isEmpty()) return@mapNotNull null

            val key = identityKey(artist, title)
            if (!seen.add(key)) return@mapNotNull null

            val mbid = item.mbid?.trim()?.takeIf { it.isNotEmpty() }
            Track(
                id = mbid ?: deterministicId(key),
                title = title,
                artist = artist,
                mbid = mbid,
                imageUrl = imageUrlOf(item.image),
            )
        }
    }

    /** 소문자 변환, 앞뒤 공백 제거한 "가수|제목" */
    fun identityKey(artist: String, title: String): String = "${artist.trim().lowercase()}|${title.trim().lowercase()}"

    /**
     * 같은 키는 항상 같은 UUID가 된다 (이름 기반 UUID). 매번 달라지는 임의 UUID는 쓰지 않는다 (WTR-010, OQ-SRC-003).
     * 내부적으로 MD5를 쓰지만 보안이 아닌 식별 목적이다.
     */
    fun deterministicId(key: String): String = UUID.nameUUIDFromBytes(key.toByteArray(Charsets.UTF_8)).toString()

    /** extralarge 우선, 없으면 비어있지 않은 첫 값. 더미 이미지는 제외하고 http는 https로 바꾼다 */
    private fun imageUrlOf(images: List<LastFmTopTracksResponse.Image>): String? {
        val raw = images.firstOrNull { it.size == PREFERRED_IMAGE_SIZE && !it.text.isNullOrBlank() }?.text
            ?: images.firstOrNull { !it.text.isNullOrBlank() }?.text
            ?: return null
        val url = raw.trim()
        if (url.contains(DUMMY_IMAGE_HASH)) return null
        return if (url.startsWith("http://")) "https://" + url.removePrefix("http://") else url
    }
}
