# COM (Common - 공통) 정책 목록

원격 이미지 캐시 및 지연 재시도, 전역 에러 알럿 및 로딩 표준, Spotify 인증 토큰 관리 등 전역 공통 정책입니다.

| 정책 번호 | 상태 | 정책 제목 | 주요 근거 |
| :--- | :---: | :--- | :--- |
| **[COM-001](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/COM/COM-001-remote-image-loading-retry.md)** | 확정 | 원격 이미지 비동기 로딩 및 지연 재시도 | `MusicSearch/Core/Util/UIImageView+RemoteImage.swift:12-38` |
| **[COM-002](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/COM/COM-002-global-error-presentation-standard.md)** | 확정 | 전역 에러 알럿 프레젠테이션 표준 | `MusicSearch/Core/Util/ErrorPresentable.swift:17-43` |
| **[COM-003](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/COM/COM-003-global-loading-indicator-standard.md)** | 확정 | 전역 로딩 인디케이터 표준 규격 | `MusicSearch/Core/Util/LoadingPresentable.swift:17-24` |
| **[COM-004](file:///c:/Users/user/Desktop/Project/MusicSearch/Docs/policies/COM/COM-004-spotify-token-refresh-and-fallback.md)** | 확정 | Spotify 자격증명 토큰 자동 갱신 및 웹 Fallback | `MusicSearch/Core/Infrastructure/Spotify/SpotifyAppService.swift:50-88` |
