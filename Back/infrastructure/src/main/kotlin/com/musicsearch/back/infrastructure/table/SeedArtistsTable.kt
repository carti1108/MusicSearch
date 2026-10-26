package com.musicsearch.back.infrastructure.table

/** `seed-artists.json`: iTunes Search로 차트 밖 곡을 채울 아티스트 목록 (REC-001 3절, 해외 우선) */
data class SeedArtistsTable(val artists: List<String> = emptyList())
