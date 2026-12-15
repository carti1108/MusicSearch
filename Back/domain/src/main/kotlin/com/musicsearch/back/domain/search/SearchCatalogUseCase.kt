package com.musicsearch.back.domain.search

/** 검색어·지역·앨범 ID가 규칙에 맞지 않음 (COM-008 INVALID_REQUEST) */
class InvalidSearchRequestException(message: String) : RuntimeException(message)

/** 앱의 곡·앨범 검색 (ARC-010, ADR-0025). 입력을 검증하고 곡·앨범 각 최대 20건을 찾는다 */
class SearchCatalogUseCase(private val source: MusicSearchSource) {

    fun tracks(query: String, market: String?): List<SearchedTrack> =
        source.searchTracks(validQuery(query), validMarket(market), RESULT_LIMIT)

    fun albums(query: String, market: String?): List<SearchedAlbum> =
        source.searchAlbums(validQuery(query), validMarket(market), RESULT_LIMIT)

    fun albumTracks(albumId: String, market: String?): List<AlbumTrack> {
        // 경로에 들어가므로 영문·숫자만 받는다
        if (!ALBUM_ID.matches(albumId)) throw InvalidSearchRequestException("앨범 ID 형식 오류")
        return source.albumTracks(albumId, validMarket(market))
    }

    private fun validQuery(query: String): String {
        val trimmed = query.trim()
        if (trimmed.isEmpty() || trimmed.length > MAX_QUERY_LENGTH) throw InvalidSearchRequestException("검색어 길이 오류")
        return trimmed
    }

    private fun validMarket(market: String?): String? {
        if (market == null) return null
        if (!MARKET.matches(market)) throw InvalidSearchRequestException("지역 형식 오류")
        return market.uppercase()
    }

    companion object {
        const val RESULT_LIMIT = 20
        const val MAX_QUERY_LENGTH = 200
        private val MARKET = Regex("^[A-Za-z]{2}$")
        private val ALBUM_ID = Regex("^[A-Za-z0-9]{1,64}$")
    }
}
