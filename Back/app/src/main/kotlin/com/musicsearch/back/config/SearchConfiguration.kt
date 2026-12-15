package com.musicsearch.back.config

import com.musicsearch.back.domain.search.MusicSearchSource
import com.musicsearch.back.domain.search.SearchCatalogUseCase
import org.springframework.context.annotation.Bean
import org.springframework.context.annotation.Configuration

/** 앱의 곡·앨범 검색 조립 (ARC-010, ADR-0025). 검색 출처는 [MusicSearchSource] 구현 하나만 바꾸면 된다 */
@Configuration
class SearchConfiguration {

    @Bean
    fun searchCatalogUseCase(source: MusicSearchSource) = SearchCatalogUseCase(source)
}
