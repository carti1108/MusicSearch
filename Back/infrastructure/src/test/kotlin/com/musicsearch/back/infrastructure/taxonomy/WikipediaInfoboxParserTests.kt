package com.musicsearch.back.infrastructure.taxonomy

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class WikipediaInfoboxParserTests {

    @Test
    fun `장르정보상자가있는문서를_읽으면_각주를빼고칸별링크를주는지`() {
        // given
        val wikitext = """
            {{Short description|Genre}}
            {{Infobox music genre
            | name = Deconstructed club
            | stylistic_origins = {{hlist|[[Electronic dance music|EDM]]|[[Jersey club]]<ref>{{cite web|title=[[AllMusic]]}}</ref>|[[Grime (music genre)#History|grime]]}}
            | cultural_origins = Late 2010s, [[New York City]]
            | subgenres = [[Bubblegum bass]]<ref name="x"/>
            | derivatives = <!-- [[Hidden genre]] -->
            | fusiongenres = [[File:Icon.png|20px]] [[Hyperpop]]
            }}
            '''Deconstructed club''' is a [[genre]].
        """.trimIndent()

        // when
        val links = WikipediaInfoboxParser.parse(wikitext)

        // then
        assertEquals(
            WikipediaInfoboxLinks(
                origins = listOf("Electronic dance music", "Jersey club", "Grime (music genre)"),
                subgenres = listOf("Bubblegum bass"),
                derivatives = emptyList(),
                fusions = listOf("Hyperpop"),
            ),
            links,
        )
    }

    @Test
    fun `장르정보상자가없는문서를_읽으면_null을주는지`() {
        // given
        val wikitext = "{{Infobox person|name=X}} '''X''' is a person."

        // when / then
        assertNull(WikipediaInfoboxParser.parse(wikitext))
    }
}
