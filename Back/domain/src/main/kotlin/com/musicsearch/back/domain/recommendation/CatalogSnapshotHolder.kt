package com.musicsearch.back.domain.recommendation

import com.musicsearch.back.domain.common.SourceKind
import com.musicsearch.back.domain.common.SourceUnavailableException
import java.util.concurrent.atomic.AtomicReference

/**
 * 현재 카탈로그 스냅샷. 수집이 끝나면 [replace]로 참조를 한 번에 바꾸고, 그 전에 꺼낸 스냅샷은 그대로 쓴다 (REC-001 3절).
 */
class CatalogSnapshotHolder(initial: CatalogSnapshot) {
    private val reference = AtomicReference(initial)

    /** @throws SourceUnavailableException 카탈로그가 비어 있을 때 (WTR-007, 첫 기동 직후 등) */
    fun current(): CatalogSnapshot {
        val snapshot = reference.get()
        if (snapshot.isEmpty) throw SourceUnavailableException(SourceKind.TRACKS, "catalog", "카탈로그 비어 있음")
        return snapshot
    }

    fun replace(next: CatalogSnapshot) = reference.set(next)
}
