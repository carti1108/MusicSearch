package com.musicsearch.back.infrastructure.taxonomy

import org.apache.commons.compress.archivers.tar.TarArchiveEntry
import org.apache.commons.compress.archivers.tar.TarArchiveOutputStream
import org.apache.commons.compress.compressors.bzip2.BZip2CompressorOutputStream
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import kotlin.test.Test
import kotlin.test.assertEquals

class MusicBrainzDumpReaderTests {

    private fun dump(vararg files: Pair<String, String>): ByteArrayInputStream {
        val bytes = ByteArrayOutputStream()
        TarArchiveOutputStream(BZip2CompressorOutputStream(bytes)).use { tar ->
            files.forEach { (name, body) ->
                val data = body.toByteArray()
                tar.putArchiveEntry(TarArchiveEntry(name).apply { size = data.size.toLong() })
                tar.write(data)
                tar.closeArchiveEntry()
            }
        }
        return ByteArrayInputStream(bytes.toByteArray())
    }

    @Test
    fun `장르관계가담긴덤프가있을때_읽으면_장르와관계종류를주는지`() {
        // given
        val input = dump(
            "mbdump/artist" to "1\tignored\n",
            "mbdump/genre" to "10\tgid-sg\tShoegaze\t\t0\t2020-01-01\n20\tgid-ar\talternative rock\t\t0\t2020-01-01\n",
            "mbdump/l_genre_genre" to "1\t500\t10\t20\t0\t2020-01-01\t0\t\t\n",
            "mbdump/link" to "499\t7\t\\N\n500\t1095\t\\N\n",
            "mbdump/link_type" to "1095\t\\N\t0\tlt-gid\tgenre\tgenre\tsubgenre\tdesc\tsubgenre of\thas subgenres\tsubgenre of\n7\t\\N\t0\tx\tartist\tartist\tmember\td\tmember of\thas members\tmember of\n",
            "mbdump/recording" to "never read\n",
        )

        // when
        val dump = MusicBrainzDumpReader.read(input)

        // then
        assertEquals(listOf(MusicBrainzGenre("gid-sg", "shoegaze"), MusicBrainzGenre("gid-ar", "alternative rock")), dump.genres)
        assertEquals(listOf(MusicBrainzGenreRelation("gid-sg", "gid-ar", "subgenre", "subgenre of")), dump.relations)
    }
}
