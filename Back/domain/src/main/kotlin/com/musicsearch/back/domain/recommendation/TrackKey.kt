package com.musicsearch.back.domain.recommendation

import java.text.Normalizer
import java.util.Locale

/**
 * 곡명+아티스트 정규화 키 (WTR-010). 표기만 다른 같은 곡(`Song (feat. X)`, `Song - Remastered`)이 같은 키가 된다.
 *
 * 순서: 소문자 → `(...)`·`[...]` 제거 → ` - ` 이후 제거 → `feat.`/`ft.`/`featuring` 이후 제거
 * → 문자·숫자 외를 공백으로 → 공백 압축·앞뒤 제거.
 * 문자는 영문·한글뿐 아니라 모든 언어 문자를 남긴다(일본 차트 곡이 빈 키가 되지 않도록).
 * 라틴 문자의 악센트는 지운다(`Beyoncé` = `Beyonce`). 한글·일본어 탁점은 그대로 둔다.
 * 정규화 결과가 비면(`(Intro)`, `!!!`) 원문을 소문자·공백 정리해 쓴다(서로 다른 곡이 빈 키로 합쳐지지 않도록).
 */
object TrackKey {
    private val BRACKETS = Regex("""\([^)]*\)|\[[^]]*]""")
    private val DASH_SUFFIX = Regex("""\s-\s.*$""")
    private val FEATURING = Regex("""(^|\s)(feat\.?|ft\.|featuring)(\s.*)?$""")
    private val NON_WORD = Regex("""[^\p{L}\p{N}]+""")
    private val SPACES = Regex("""\s+""")
    private val LATIN_MARKS = Regex("""(?<=\p{IsLatin})\p{Mn}+""")

    fun of(title: String, artist: String): String = "${normalize(title)}|${ofArtist(artist)}"

    fun ofArtist(artist: String): String = normalize(artist)

    private fun normalize(value: String): String {
        val lowered = value.lowercase(Locale.ROOT)
        val normalized = foldLatinAccents(lowered)
            .replace(BRACKETS, " ")
            .replace(DASH_SUFFIX, "")
            .replace(FEATURING, "")
            .replace(NON_WORD, " ")
            .replace(SPACES, " ")
            .trim()
        return normalized.ifEmpty { lowered.replace(SPACES, " ").trim() }
    }

    private fun foldLatinAccents(value: String): String {
        val decomposed = Normalizer.normalize(value, Normalizer.Form.NFKD).replace(LATIN_MARKS, "")
        return Normalizer.normalize(decomposed, Normalizer.Form.NFC)
    }
}
