package com.musicsearch.back.infrastructure.spotify

import com.musicsearch.back.domain.common.SourceUnavailableException

/**
 * Spotify 앱 토큰 공급자 (COM-007).
 * 보강 어댑터가 이 인터페이스에만 의존하게 해서, 테스트에서는 가짜 토큰 공급자를 넣는다.
 */
interface SpotifyAccessTokens {
    /** 유효한 토큰을 돌려준다. 필요하면 새로 발급한다. @throws SourceUnavailableException 발급 실패 */
    fun token(): String

    /** 401로 거절된 토큰을 버린다. 그 사이 다른 토큰으로 바뀌었으면 아무것도 하지 않는다 */
    fun invalidate(rejected: String)
}
