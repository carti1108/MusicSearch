package com.musicsearch.back.infrastructure.catalog

import com.fasterxml.jackson.module.kotlin.jacksonObjectMapper
import com.fasterxml.jackson.module.kotlin.readValue
import com.musicsearch.back.domain.catalog.ChartRank
import com.musicsearch.back.domain.catalog.TrackCatalog
import com.musicsearch.back.domain.recommendation.CatalogTrack
import java.nio.file.Files
import java.nio.file.Path
import java.sql.Connection
import java.sql.DriverManager
import java.sql.ResultSet
import java.time.Instant
import java.time.LocalDate

/**
 * SQLite 파일 카탈로그 저장소 (REC-001 3절). 파일은 git 밖 사용자 데이터 폴더에 두고, 백업은 파일 복사로 한다.
 *
 * 연결은 작업마다 열고 닫는다. 쓰기는 주간 수집 하나뿐이고, 요청 처리는 메모리 스냅샷을 쓰므로 연결 풀이 필요 없다.
 * Spring을 모르게 두고 app 모듈에서 조립한다.
 */
class SqliteTrackCatalog(dbPath: Path) : TrackCatalog {
    private val url = "jdbc:sqlite:${dbPath.toAbsolutePath()}"
    private val mapper = jacksonObjectMapper()

    init {
        dbPath.toAbsolutePath().parent?.let(Files::createDirectories)
        withConnection { connection ->
            connection.createStatement().use { statement ->
                // WAL: 수집이 쓰는 동안에도 읽기가 막히지 않게 한다 (파일에 저장되는 설정이라 한 번이면 된다)
                statement.execute("PRAGMA journal_mode=WAL")
                SCHEMA.forEach(statement::executeUpdate)
            }
        }
    }

    override fun loadAll(): List<CatalogTrack> = query("SELECT * FROM tracks ORDER BY id") { it.toTrack() }

    override fun upsert(tracks: List<CatalogTrack>) = inTransaction { connection ->
        connection.prepareStatement(
            """
            INSERT INTO tracks (id, title, artist, isrc, mbid, release_date, genres_json, popularity)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            ON CONFLICT(id) DO UPDATE SET title = excluded.title, artist = excluded.artist, isrc = excluded.isrc,
              mbid = excluded.mbid, release_date = excluded.release_date, genres_json = excluded.genres_json,
              popularity = excluded.popularity
            """.trimIndent(),
        ).use { statement ->
            tracks.forEach { track ->
                statement.setString(1, track.id)
                statement.setString(2, track.title)
                statement.setString(3, track.artist)
                statement.setString(4, track.isrc)
                statement.setString(5, track.mbid)
                statement.setString(6, track.releaseDate)
                statement.setString(7, genresJson(track.genres))
                statement.setDouble(8, track.popularity)
                statement.addBatch()
            }
            statement.executeBatch()
        }
    }

    override fun recordRanks(ranks: List<ChartRank>) = inTransaction { connection ->
        connection.prepareStatement(
            "INSERT OR IGNORE INTO chart_ranks (track_id, country, week, rank) VALUES (?, ?, ?, ?)",
        ).use { statement ->
            ranks.forEach { rank ->
                statement.setString(1, rank.trackId)
                statement.setString(2, rank.country)
                statement.setString(3, rank.week.toString())
                statement.setInt(4, rank.rank)
                statement.addBatch()
            }
            statement.executeBatch()
        }
    }

    override fun ranksSince(week: LocalDate): List<ChartRank> =
        query("SELECT * FROM chart_ranks WHERE week >= ?", week.toString()) {
            ChartRank(it.getString("track_id"), it.getString("country"), LocalDate.parse(it.getString("week")), it.getInt("rank"))
        }

    override fun tracksWithoutGenres(limit: Int): List<CatalogTrack> =
        query("SELECT * FROM tracks WHERE genres_json = '[]' ORDER BY id LIMIT ?", limit) { it.toTrack() }

    override fun updateGenres(trackId: String, genres: Set<String>) =
        update("UPDATE tracks SET genres_json = ? WHERE id = ?", genresJson(genres), trackId)

    override fun genreParents(): Map<String, Set<String>> =
        query("SELECT * FROM genre_parents") { it.getString("genre") to genres(it.getString("parents_json")) }.toMap()

    override fun saveGenreParents(genre: String, parents: Set<String>) =
        update("INSERT OR REPLACE INTO genre_parents (genre, parents_json) VALUES (?, ?)", genre, genresJson(parents))

    override fun lastRefreshedAt(): Instant? =
        query("SELECT value FROM meta WHERE key = ?", LAST_REFRESHED) { Instant.parse(it.getString("value")) }.firstOrNull()

    override fun markRefreshed(at: Instant) =
        update("INSERT OR REPLACE INTO meta (key, value) VALUES (?, ?)", LAST_REFRESHED, at.toString())

    private fun ResultSet.toTrack() = CatalogTrack(
        id = getString("id"),
        title = getString("title"),
        artist = getString("artist"),
        isrc = getString("isrc"),
        mbid = getString("mbid"),
        releaseDate = getString("release_date"),
        genres = genres(getString("genres_json")),
        popularity = getDouble("popularity"),
    )

    // 정렬해 두면 같은 장르 집합은 늘 같은 문자열이라 '[]' 비교와 diff가 안정적이다
    private fun genresJson(genres: Set<String>): String = mapper.writeValueAsString(genres.sorted())

    private fun genres(json: String): Set<String> = mapper.readValue<List<String>>(json).toSet()

    private fun <T> query(sql: String, vararg params: Any, map: (ResultSet) -> T): List<T> = withConnection { connection ->
        connection.prepareStatement(sql).use { statement ->
            params.forEachIndexed { index, value -> statement.setObject(index + 1, value) }
            statement.executeQuery().use { rows ->
                buildList { while (rows.next()) add(map(rows)) }
            }
        }
    }

    private fun update(sql: String, vararg params: Any) {
        withConnection { connection ->
            connection.prepareStatement(sql).use { statement ->
                params.forEachIndexed { index, value -> statement.setObject(index + 1, value) }
                statement.executeUpdate()
            }
        }
    }

    private fun inTransaction(block: (Connection) -> Unit) = withConnection { connection ->
        connection.autoCommit = false
        try {
            block(connection)
            connection.commit()
        } catch (e: Exception) {
            connection.rollback()
            throw e
        }
    }

    private fun <T> withConnection(block: (Connection) -> T): T = DriverManager.getConnection(url).use(block)

    private companion object {
        const val LAST_REFRESHED = "last_refreshed_at"
        val SCHEMA = listOf(
            """
            CREATE TABLE IF NOT EXISTS tracks (
              id TEXT PRIMARY KEY, title TEXT NOT NULL, artist TEXT NOT NULL, isrc TEXT, mbid TEXT,
              release_date TEXT, genres_json TEXT NOT NULL, popularity REAL NOT NULL
            )
            """.trimIndent(),
            """
            CREATE TABLE IF NOT EXISTS chart_ranks (
              track_id TEXT NOT NULL, country TEXT NOT NULL, week TEXT NOT NULL, rank INTEGER NOT NULL,
              PRIMARY KEY (track_id, country, week)
            )
            """.trimIndent(),
            "CREATE TABLE IF NOT EXISTS genre_parents (genre TEXT PRIMARY KEY, parents_json TEXT NOT NULL)",
            "CREATE TABLE IF NOT EXISTS meta (key TEXT PRIMARY KEY, value TEXT NOT NULL)",
        )
    }
}
