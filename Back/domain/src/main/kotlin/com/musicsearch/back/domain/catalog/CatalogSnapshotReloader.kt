package com.musicsearch.back.domain.catalog

import com.musicsearch.back.domain.recommendation.CatalogSnapshot
import com.musicsearch.back.domain.recommendation.CatalogSnapshotHolder
import com.musicsearch.back.domain.recommendation.TrackVectorizer

/**
 * 저장소의 카탈로그 + 직접 지정 표로 새 스냅샷을 만들어 교체한다 (REC-001 3절).
 * 기동과 수집이 모두 이 한 곳을 거친다.
 */
class CatalogSnapshotReloader(
    private val catalog: TrackCatalog,
    private val overrides: GenreOverrides,
    private val vectorizer: TrackVectorizer,
    private val snapshots: CatalogSnapshotHolder,
) {
    fun reload() = snapshots.replace(build(catalog, overrides, vectorizer))

    companion object {
        /** 기동 시 첫 스냅샷처럼 [CatalogSnapshotHolder]를 만들기 전에도 쓴다 */
        fun build(catalog: TrackCatalog, overrides: GenreOverrides, vectorizer: TrackVectorizer): CatalogSnapshot =
            CatalogSnapshot(overrides.applyToAll(catalog.loadAll()), vectorizer)
    }
}
