package com.musicsearch.back.api.search

import com.musicsearch.back.domain.search.AlbumTrack
import com.musicsearch.back.domain.search.SearchCatalogUseCase
import com.musicsearch.back.domain.search.SearchedAlbum
import com.musicsearch.back.domain.search.SearchedTrack
import org.springframework.web.bind.annotation.GetMapping
import org.springframework.web.bind.annotation.PathVariable
import org.springframework.web.bind.annotation.RequestMapping
import org.springframework.web.bind.annotation.RequestParam
import org.springframework.web.bind.annotation.RestController

/**
 * 앱의 곡·앨범 검색 API (ARC-010, ADR-0025). 곡·앨범 각 최대 20건.
 *
 * 빈 검색어·200자 초과·잘못된 지역은 400 `INVALID_REQUEST`, Spotify 실패는 502 `SEARCH_UNAVAILABLE` (COM-008).
 */
@RestController
@RequestMapping("/api/v1/search")
class SearchController(private val searchCatalog: SearchCatalogUseCase) {

    @GetMapping("/tracks")
    fun tracks(@RequestParam q: String, @RequestParam(required = false) market: String?): TrackSearchResponse =
        TrackSearchResponse(searchCatalog.tracks(q, market))

    @GetMapping("/albums")
    fun albums(@RequestParam q: String, @RequestParam(required = false) market: String?): AlbumSearchResponse =
        AlbumSearchResponse(searchCatalog.albums(q, market))

    @GetMapping("/albums/{albumId}/tracks")
    fun albumTracks(@PathVariable albumId: String, @RequestParam(required = false) market: String?): AlbumTracksResponse =
        AlbumTracksResponse(searchCatalog.albumTracks(albumId, market))
}

data class TrackSearchResponse(val tracks: List<SearchedTrack>)

data class AlbumSearchResponse(val albums: List<SearchedAlbum>)

data class AlbumTracksResponse(val tracks: List<AlbumTrack>)
