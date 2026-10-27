package com.musicsearch.back.api.curation

import com.musicsearch.back.api.error.ApiExceptionHandler
import com.musicsearch.back.domain.catalog.GenreOverride
import com.musicsearch.back.domain.catalog.GenreOverrides
import com.musicsearch.back.domain.catalog.GenreSource
import com.musicsearch.back.domain.curation.FindSimilarTracksUseCase
import com.musicsearch.back.domain.curation.SimilarTracks
import com.musicsearch.back.domain.curation.SimilarTracksCache
import com.musicsearch.back.domain.curation.TrackEnrichment
import com.musicsearch.back.domain.recommendation.CatalogSimilarTrackRecommender
import com.musicsearch.back.domain.recommendation.CatalogSnapshot
import com.musicsearch.back.domain.recommendation.CatalogSnapshotHolder
import com.musicsearch.back.domain.recommendation.CosineGenreSimilarity
import com.musicsearch.back.domain.recommendation.GenreMoodTable
import com.musicsearch.back.domain.recommendation.GenreTaxonomy
import com.musicsearch.back.domain.recommendation.NoveltyDecayScoring
import com.musicsearch.back.domain.recommendation.RecommendationSettings
import com.musicsearch.back.domain.recommendation.SimilarTrackRecommender
import com.musicsearch.back.domain.recommendation.SparseVector
import com.musicsearch.back.domain.recommendation.TrackSelector
import com.musicsearch.back.domain.recommendation.TrackVectorizer
import com.musicsearch.back.domain.track.MusicApp
import com.musicsearch.back.domain.track.Track
import com.musicsearch.back.domain.track.TrackLink
import com.musicsearch.back.domain.track.TrackMetadataEnricher
import org.springframework.test.web.servlet.MockMvc
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.content
import org.springframework.test.web.servlet.result.MockMvcResultMatchers.status
import org.springframework.test.web.servlet.setup.MockMvcBuilders
import java.time.Duration
import kotlin.random.Random
import kotlin.test.Test

/** 서버를 띄우지 않고 진짜 UseCase에 가짜 포트를 꽂아 디깅 API의 응답과 실패 변환을 확인한다 */
class SimilarTracksApiTests {

    private val track = Track(
        id = "isrc:A", title = "Song", artist = "Artist", mbid = null,
        imageUrl = "https://i/640.jpg", thumbnailUrl = "https://i/64.jpg",
        albumTitle = "Album", albumType = "single", releaseDate = "2021-05",
        link = TrackLink(MusicApp.SPOTIFY, "https://open.spotify.com/track/abc", TrackLink.Kind.TRACK),
    )

    private val enricher = object : TrackMetadataEnricher {
        override val app = MusicApp.SPOTIFY
        override fun enrich(tracks: List<Track>): List<Track> = tracks
    }
    private val noCache = object : SimilarTracksCache {
        override fun get(seedKey: String, app: MusicApp): SimilarTracks? = null
        override fun put(seedKey: String, app: MusicApp, result: SimilarTracks, ttl: Duration) = Unit
    }

    private fun mockMvc(recommender: SimilarTrackRecommender): MockMvc = MockMvcBuilders
        .standaloneSetup(SimilarTracksController(FindSimilarTracksUseCase(recommender, TrackEnrichment(listOf(enricher)), noCache)))
        .setControllerAdvice(ApiExceptionHandler())
        .build()

    private val fixed = mockMvc(object : SimilarTrackRecommender {
        override fun recommend(title: String, artist: String, limit: Int): List<Track> = listOf(track)
    })

    @Test
    fun `title과 artist로 시드와 곡 목록을 돌려준다`() {
        fixed.perform(get("/api/v1/curation/similar").param("title", "Get Lucky").param("artist", "Daft Punk"))
            .andExpect(status().isOk)
            .andExpect(
                content().json(
                    """
                    {"seed": {"title": "Get Lucky", "artist": "Daft Punk"},
                     "tracks": [{"id": "isrc:A", "mbid": null, "title": "Song", "artist": "Artist",
                       "imageUrl": "https://i/640.jpg", "thumbnailUrl": "https://i/64.jpg", "albumTitle": "Album",
                       "albumType": "single", "releaseDate": "2021-05", "spotifyUrl": "https://open.spotify.com/track/abc",
                       "link": {"url": "https://open.spotify.com/track/abc", "kind": "track"}}]}
                    """.trimIndent(),
                    true,
                ),
            )
    }

    @Test
    fun `모르는 app이면 400 INVALID_REQUEST다`() {
        fixed.perform(get("/api/v1/curation/similar").param("title", "Get Lucky").param("artist", "Daft Punk").param("app", "melon"))
            .andExpect(status().isBadRequest)
            .andExpect(content().json("""{"code": "INVALID_REQUEST"}"""))
    }

    @Test
    fun `artist가 없으면 400 INVALID_REQUEST다`() {
        fixed.perform(get("/api/v1/curation/similar").param("title", "Get Lucky"))
            .andExpect(status().isBadRequest)
            .andExpect(content().json("""{"code": "INVALID_REQUEST"}"""))
    }

    @Test
    fun `공백 title이면 400 INVALID_REQUEST다`() {
        fixed.perform(get("/api/v1/curation/similar").param("title", "  ").param("artist", "Daft Punk"))
            .andExpect(status().isBadRequest)
            .andExpect(content().json("""{"code": "INVALID_REQUEST"}"""))
    }

    @Test
    fun `카탈로그가 비어 있으면 502 TRACKS_UNAVAILABLE이다`() {
        val settings = RecommendationSettings()
        val vectorizer = TrackVectorizer(
            object : GenreTaxonomy {
                override fun categoryOf(genre: String): String? = null
            },
            object : GenreMoodTable {
                override fun moodOfCategory(category: String) = SparseVector.EMPTY
                override fun moodOverride(genre: String): SparseVector? = null
            },
            settings,
        )
        val emptyCatalog = CatalogSimilarTrackRecommender(
            snapshots = CatalogSnapshotHolder(CatalogSnapshot(emptyList(), vectorizer)),
            vectorizer = vectorizer,
            genreSource = object : GenreSource {
                override fun recordingGenres(isrc: String?, title: String, artist: String) = setOf("house")
            },
            overrides = object : GenreOverrides {
                override fun genresOf(title: String, artist: String) = emptySet<String>()
                override fun all() = emptyList<GenreOverride>()
            },
            genreSimilarity = CosineGenreSimilarity,
            scoring = NoveltyDecayScoring(settings.lambda),
            selector = TrackSelector(settings, Random(0)),
            settings = settings,
        )

        mockMvc(emptyCatalog).perform(get("/api/v1/curation/similar").param("title", "Get Lucky").param("artist", "Daft Punk"))
            .andExpect(status().isBadGateway)
            .andExpect(content().json("""{"code": "TRACKS_UNAVAILABLE"}"""))
    }
}
