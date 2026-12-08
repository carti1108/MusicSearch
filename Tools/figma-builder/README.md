# MusicSearch DS Builder (Figma 개발 플러그인)

[MusicSearch Design System](https://www.figma.com/design/jyKw2UjvB0l4N1Ie6Ffinz) Figma 파일의 초안을 다시 만드는 플러그인입니다. Figma MCP 커넥터의 호출 한도(Starter 월 20회)와 상관없이 Figma 안에서 직접 실행됩니다.

## 하는 일

- **변수**: `code.js`의 색 표(`PRIMITIVE_ADDITIONS`, `SEMANTIC_COLORS`)대로 색 변수를 만들거나 값을 덮어씁니다. 색을 바꿀 때는 이 표를 고칩니다. 라이트 값은 `semantic` 컬렉션의 `light/color/...` 변수입니다 (Starter 요금제는 컬렉션마다 모드 1개).
- **텍스트 스타일**: `display/xl`, `rank/lg`, `rank/md`를 추가하고 변수에 바인딩합니다.
- **Tokens 페이지**: 색·타입 견본(`Tokens Specimen`)을 다시 만듭니다.
- **Components / Screens 페이지**: 전부 지우고 다크·라이트 두 벌로 다시 만듭니다. 라이트 컴포넌트는 오른쪽 열, 라이트 화면은 아래 줄에 `(light)`를 붙여 그립니다. 이 두 페이지는 플러그인이 소유하므로 직접 고친 내용은 사라집니다. 고칠 것은 플러그인 코드에 반영합니다.
- **화면**: 지금 앱의 아카이브·지도 탭을 그립니다. 아카이브(캐러셀·리스트·앨범 벽), 필터 시트, 곡·앨범 검색, 기록 편집 시트, 스마트 폴더, 폴더 상세, 장르 맵(MAP-001)과 내 영역·미개척 시트입니다. 예시 데이터는 앱의 DEBUG 시드(`MockArchiveSeed`)이고, 장르 맵의 글자 위치는 실제 좌표가 아닌 예시입니다.
- **Build Report**: Screens 페이지 아래에 자기 점검 결과(배경 채우기, 요소 위치, 오류)를 남깁니다.

## 실행

1. Figma **데스크톱 앱**에서 파일을 엽니다 (개발 플러그인은 데스크톱 앱에서만 불러올 수 있음).
2. 처음 한 번: Ctrl + / → "매니페스트에서 플러그인 가져오기" → 이 폴더의 `manifest.json`.
3. Ctrl + / → `MusicSearch DS Builder` → Enter. `code.js`를 고치면 다음 실행 때 자동으로 다시 읽습니다.

## 메모

- 표준 Plugin API만 씁니다 (MCP 전용 도우미 `figma.createAutoLayout` 등 사용 금지).
- 변수에 바인딩한 색에 불투명도를 주면 렌더링에서 무시됩니다. 반투명 덮개는 바인딩 없는 색을 씁니다.
- 자동 레이아웃 프레임의 방향은 만들 때 정합니다. 나중에 `layoutMode`를 바꾸면 너비가 "내용에 맞춤"으로 되돌아갑니다.
- 커버플로우(아카이브 캐러셀)는 앱의 `CATransform3D` 공식으로 계산한 사다리꼴 근사입니다. Figma에는 3D 변환이 없습니다.
- SF Pro·SF Mono는 공유 파일에서 렌더링되지 않아 Inter·Roboto Mono로 미리보기합니다.
