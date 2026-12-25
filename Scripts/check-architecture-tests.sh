#!/usr/bin/env bash
# check-architecture.sh 테스트. 파일 하나짜리 임시 저장소를 만들어 규칙마다 막는지, 통과시키는지 확인한다.
# 사용법: Scripts/check-architecture-tests.sh
set -uo pipefail

script="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/check-architecture.sh"
workspace="$(mktemp -d)"
trap 'rm -rf "$workspace"' EXIT
passed=0
failed=0

# check <파일 경로> <import 문>: 그 줄 하나만 있는 저장소를 검사한다. 결과는 output, status에 남는다.
check() {
    local root="$workspace/repo"
    rm -rf "$root"
    mkdir -p "$root/Shared" "$root/MusicSearch" "$root/$(dirname "$1")"
    printf '%s\n' "$2" > "$root/$1"
    output="$("$script" "$root" 2>&1)"
    status=$?
}

report() {
    if [ "$1" = ok ]; then
        passed=$((passed + 1))
    else
        failed=$((failed + 1))
        printf '실패: %s\n  종료 코드 %s, 출력: %s\n' "$2" "$status" "$output"
    fi
}

# 막아야 하는 import. 종료 코드 1이고, 어긴 위치와 모듈을 알려야 한다.
rejects() {
    check "$1" "$2"
    if [ "$status" -eq 1 ] && [[ "$output" == *"$1:1: $3 "* ]]; then report ok; else report fail "막지 않음 · $1 · $2"; fi
}

# 허용하는 import.
accepts() {
    check "$1" "$2"
    if [ "$status" -eq 0 ]; then report ok; else report fail "잘못 막음 · $1 · $2"; fi
}

# --- Shared 화면: Data·Infrastructure와 다른 화면의 구현을 모른다
rejects Shared/Features/Archive/Sources/A.swift 'import SharedArchiveData' SharedArchiveData
rejects Shared/Features/Archive/Sources/A.swift 'import SharedArchiveInfrastructure' SharedArchiveInfrastructure
rejects Shared/Features/Archive/Sources/A.swift 'import SharedFeatureSearch' SharedFeatureSearch
rejects Shared/Features/Archive/Sources/A.swift 'import SharedAppRoot' SharedAppRoot
rejects Shared/Features/Archive/Sources/A.swift 'import UIKit' UIKit
rejects Shared/Features/Archive/Interface/Sources/A.swift 'import SharedFeatureArchive' SharedFeatureArchive
rejects Shared/Features/Archive/Testing/Sources/A.swift 'import SharedFeatureArchive' SharedFeatureArchive
rejects Shared/Features/Archive/Testing/Sources/A.swift 'import Testing' Testing
rejects Shared/Features/Archive/Tests/A.swift 'import SharedArchiveData' SharedArchiveData
rejects Shared/Features/Archive/Tests/A.swift 'import SharedFeatureSearch' SharedFeatureSearch
rejects Shared/Features/Common/Sources/A.swift 'import SharedFeatureArchiveInterface' SharedFeatureArchiveInterface
accepts Shared/Features/Archive/Sources/A.swift 'import SharedArchiveDomain'
accepts Shared/Features/Archive/Sources/A.swift 'import SharedFeatureArchiveInterface'
accepts Shared/Features/Archive/Sources/A.swift 'import SharedPresentation'
accepts Shared/Features/Archive/Sources/A.swift 'import RIBs'
accepts Shared/Features/Archive/Tests/A.swift '@testable import SharedFeatureArchive'
accepts Shared/Features/Archive/Tests/A.swift 'import SharedSearchTesting'

# --- Shared Domain: 순수 Swift이고, 영역 의존은 Common ← Archive ← 나머지 한 방향이다
rejects Shared/Core/Domain/Archive/Sources/A.swift 'import Foundation' Foundation
rejects Shared/Core/Domain/Archive/Sources/A.swift 'import RIBs' RIBs
rejects Shared/Core/Domain/Archive/Sources/A.swift 'import SharedArchiveData' SharedArchiveData
rejects Shared/Core/Domain/Archive/Sources/A.swift 'import SharedSearchDomain' SharedSearchDomain
rejects Shared/Core/Domain/Common/Sources/A.swift 'import SharedArchiveDomain' SharedArchiveDomain
rejects Shared/Core/Domain/Search/Sources/A.swift 'import SharedGenreMapDomain' SharedGenreMapDomain
rejects Shared/Core/Domain/Archive/Tests/A.swift 'import SharedArchiveData' SharedArchiveData
accepts Shared/Core/Domain/Archive/Sources/A.swift 'import SharedCommonDomain'
accepts Shared/Core/Domain/Search/Sources/A.swift 'import SharedArchiveDomain'
accepts Shared/Core/Domain/Archive/Tests/A.swift 'import SharedArchiveTesting'

# --- Shared Data: Infrastructure와 다른 영역의 Data를 모른다
rejects Shared/Core/Data/Archive/Sources/A.swift 'import SharedArchiveInfrastructure' SharedArchiveInfrastructure
rejects Shared/Core/Data/Archive/Sources/A.swift 'import SharedNetworkInfrastructure' SharedNetworkInfrastructure
rejects Shared/Core/Data/Archive/Sources/A.swift 'import SharedSearchData' SharedSearchData
rejects Shared/Core/Data/Archive/Sources/A.swift 'import SharedSearchDomain' SharedSearchDomain
rejects Shared/Core/Data/Archive/Sources/A.swift 'import Foundation' Foundation
accepts Shared/Core/Data/Archive/Sources/A.swift 'import SharedArchiveDomain'

# --- Shared Infrastructure: 자기 영역의 Data와 기술 Infrastructure만 안다
rejects Shared/Core/Infrastructure/Archive/Sources/A.swift 'import SharedSearchData' SharedSearchData
rejects Shared/Core/Infrastructure/Archive/Sources/A.swift 'import SharedSearchInfrastructure' SharedSearchInfrastructure
rejects Shared/Core/Infrastructure/Network/Sources/A.swift 'import SharedArchiveDomain' SharedArchiveDomain
accepts Shared/Core/Infrastructure/Archive/Sources/A.swift 'import SharedArchiveData'
accepts Shared/Core/Infrastructure/Archive/Sources/A.swift 'import SharedNetworkInfrastructure'
accepts Shared/Core/Infrastructure/Network/Sources/A.swift 'import FoundationEssentials'

# --- 조립 모듈은 모두 안다. Shared/App은 시스템 프레임워크를, 운영 코드에서는 테스트 대역도 쓰지 않는다
rejects Shared/App/Sources/A.swift 'import Foundation' Foundation
rejects Shared/App/Sources/A.swift 'import UIKit' UIKit
rejects Shared/App/Sources/A.swift 'import Testing' Testing
rejects Shared/App/Sources/A.swift 'import SharedArchiveTesting' SharedArchiveTesting
rejects Shared/App/Sources/A.swift 'import SharedFeatureArchiveTesting' SharedFeatureArchiveTesting
rejects Shared/App/Sources/A.swift 'import MSDomain' MSDomain
rejects Shared/App/Tests/A.swift 'import UIKit' UIKit
accepts Shared/App/Sources/A.swift 'import SharedArchiveInfrastructure'
accepts Shared/App/Sources/A.swift 'import SharedArchiveData'
accepts Shared/App/Sources/A.swift 'import SharedFeatureArchive'
accepts Shared/App/Sources/A.swift 'import RIBs'
accepts Shared/App/Tests/A.swift 'import Testing'
accepts Shared/App/Tests/A.swift '@testable import SharedAppRoot'
accepts Shared/App/Tests/A.swift 'import SharedFeatureArchiveTesting'
accepts MusicSearch/App/Sources/A.swift 'import SharedAppRoot'

# --- iOS: Platform과 화면은 앱을 거꾸로 알지 않고, 서로의 구현도 모른다
rejects MusicSearch/Platform/Sources/A.swift 'import SharedAppRoot' SharedAppRoot
rejects MusicSearch/Platform/Sources/A.swift 'import SharedFeatureArchiveInterface' SharedFeatureArchiveInterface
rejects MusicSearch/Platform/Sources/A.swift 'import IOSScreens' IOSScreens
rejects MusicSearch/Platform/Tests/A.swift 'import SharedAppRoot' SharedAppRoot
rejects MusicSearch/Screens/Sources/Archive/A.swift 'import SharedAppRoot' SharedAppRoot
rejects MusicSearch/Screens/Sources/Archive/A.swift 'import IOSPlatform' IOSPlatform
rejects MusicSearch/Screens/Sources/Archive/A.swift 'import SharedArchiveData' SharedArchiveData
rejects MusicSearch/Screens/Sources/Archive/A.swift 'import SharedFeatureArchive' SharedFeatureArchive
rejects MusicSearch/Screens/Sources/Archive/A.swift 'import MSInfrastructure' MSInfrastructure
rejects MusicSearch/Screens/Examples/GenreMap/Sources/A.swift 'import IOSPlatform' IOSPlatform
rejects MusicSearch/Screens/Examples/GenreMap/Sources/A.swift 'import SharedFeatureArchive' SharedFeatureArchive
rejects MusicSearch/Core/Domain/Entities/A.swift 'import UIKit' UIKit
rejects MusicSearch/Core/Domain/Entities/A.swift 'import MSInfrastructure' MSInfrastructure
rejects MusicSearch/Core/Util/A.swift 'import MSDomain' MSDomain
rejects MusicSearch/Core/DesignSystem/Sources/A.swift 'import SharedArchiveDomain' SharedArchiveDomain
rejects MusicSearch/Core/Infrastructure/Spotify/A.swift 'import IOSPlatform' IOSPlatform
rejects MusicSearch/Core/Infrastructure/Spotify/A.swift 'import MSTesting' MSTesting
accepts MusicSearch/Core/Infrastructure/Spotify/Tests/A.swift 'import MSTesting'
accepts MusicSearch/Platform/Sources/A.swift 'import SharedArchiveDomain'
accepts MusicSearch/Platform/Sources/A.swift 'import SwiftData'
accepts MusicSearch/Screens/Sources/Archive/A.swift 'import SharedFeatureArchiveInterface'
accepts MusicSearch/Screens/Sources/Archive/A.swift 'import SwiftUI'
# AppRoot가 요구하는 화면 팩토리와 루트 뷰를 구현하는 두 파일만 앱 계약을 안다
accepts MusicSearch/Screens/Sources/IOSViewFactory.swift 'import SharedAppRoot'
accepts MusicSearch/Screens/Sources/Root/RootViewController.swift 'import SharedAppRoot'
accepts MusicSearch/Screens/Examples/GenreMap/Sources/A.swift 'import SharedFeatureGenreMap'
accepts MusicSearch/Screens/Examples/GenreMap/Sources/A.swift 'import SharedGenreMapTesting'

# --- iOS 운영 코드는 테스트 프레임워크와 테스트 대역을 쓰지 않는다. 시스템 프레임워크를 허용해도 Testing·XCTest는 막는다
rejects MusicSearch/App/Sources/A.swift 'import Testing' Testing
rejects MusicSearch/App/Sources/A.swift 'import XCTest' XCTest
rejects MusicSearch/App/Sources/A.swift 'import SharedArchiveTesting' SharedArchiveTesting
rejects MusicSearch/App/Sources/A.swift 'import SharedFeatureArchiveTesting' SharedFeatureArchiveTesting
rejects MusicSearch/App/Sources/A.swift 'import MSTesting' MSTesting
rejects MusicSearch/Platform/Sources/A.swift 'import Testing' Testing
rejects MusicSearch/Platform/Sources/A.swift 'import XCTest' XCTest
rejects MusicSearch/Platform/Sources/A.swift 'import SharedArchiveTesting' SharedArchiveTesting
rejects MusicSearch/Screens/Sources/IOSViewFactory.swift 'import Testing' Testing
rejects MusicSearch/Screens/Sources/Root/RootViewController.swift 'import XCTest' XCTest
rejects MusicSearch/Screens/Sources/Archive/A.swift 'import Testing' Testing
rejects MusicSearch/Screens/Sources/Archive/A.swift 'import XCTest' XCTest
rejects MusicSearch/Screens/Sources/Archive/A.swift 'import SharedArchiveTesting' SharedArchiveTesting
rejects MusicSearch/Screens/Examples/Common/A.swift 'import XCTest' XCTest
rejects MusicSearch/Screens/Examples/GenreMap/Sources/A.swift 'import Testing' Testing
rejects MusicSearch/Core/DesignSystem/Sources/A.swift 'import Testing' Testing
rejects MusicSearch/Core/DesignSystem/Example/Sources/A.swift 'import XCTest' XCTest
rejects MusicSearch/Core/Util/A.swift 'import XCTest' XCTest
rejects MusicSearch/Core/Domain/Entities/A.swift 'import Testing' Testing
rejects MusicSearch/Core/Infrastructure/Spotify/A.swift 'import Testing' Testing
rejects MusicSearch/Core/Testing/Sources/A.swift 'import Testing' Testing
rejects MusicSearch/Core/Testing/Sources/A.swift 'import XCTest' XCTest
accepts MusicSearch/App/Tests/A.swift 'import Testing'
accepts MusicSearch/App/Tests/A.swift 'import SharedArchiveTesting'
accepts MusicSearch/Platform/Tests/A.swift 'import Testing'
accepts MusicSearch/Platform/Tests/A.swift 'import XCTest'
accepts MusicSearch/Screens/Tests/A.swift 'import Testing'
accepts MusicSearch/Core/DesignSystem/Tests/A.swift 'import Testing'
accepts MusicSearch/Core/DesignSystem/Tests/A.swift '@testable import MSDesignSystem'
accepts MusicSearch/Core/DesignSystem/Example/Sources/A.swift 'import MSDesignSystem'
accepts MusicSearch/Core/Domain/Tests/A.swift 'import Testing'
accepts MusicSearch/Core/Infrastructure/Spotify/Tests/A.swift 'import Testing'
accepts MusicSearch/Core/Testing/Sources/A.swift 'import MSDomain'
# DEBUG 목 기록 시드 한 파일만 Example과 같은 목 기록을 쓴다
accepts MusicSearch/App/Sources/Debug/MockArchiveSeed.swift 'import SharedArchiveTesting'
rejects MusicSearch/App/Sources/Debug/MockArchiveSeed.swift 'import Testing' Testing
rejects MusicSearch/App/Sources/Debug/MockArchiveSeed.swift 'import SharedSearchTesting' SharedSearchTesting

# --- 저장소 규칙은 Data가, 저장 엔진은 Platform만 안다
rejects Shared/Core/Data/Archive/Sources/A.swift 'import SwiftData' SwiftData
rejects Shared/Core/Data/Archive/Sources/A.swift 'import SharedArchiveTesting' SharedArchiveTesting
accepts Shared/Core/Data/Archive/Tests/A.swift 'import SharedArchiveTesting'
accepts Shared/Core/Testing/Archive/Sources/A.swift 'import SharedArchiveData'
rejects Shared/Core/Testing/Archive/Sources/A.swift 'import SharedSearchData' SharedSearchData
accepts MusicSearch/Platform/Sources/A.swift 'import SharedArchiveData'
rejects MusicSearch/Platform/Sources/A.swift 'import SharedArchiveInfrastructure' SharedArchiveInfrastructure

# --- import 문의 여러 모양
rejects Shared/Features/Archive/Sources/A.swift '@testable import SharedArchiveData' SharedArchiveData
rejects Shared/Features/Archive/Sources/A.swift '@preconcurrency public import SharedArchiveData' SharedArchiveData
rejects Shared/Features/Archive/Sources/A.swift '    import struct SharedArchiveData.TrackDTO' SharedArchiveData
rejects Shared/Features/Archive/Sources/A.swift 'import SharedArchiveData // import SharedArchiveDomain' SharedArchiveData
accepts Shared/Features/Archive/Sources/A.swift $'import RIBs\n// import SharedArchiveData'

# --- 규칙이 빠진 곳을 조용히 통과시키지 않는다
rejects Shared/Core/Presentation/Archive/Sources/A.swift 'import SharedArchiveDomain' SharedArchiveDomain
check Shared/Features/Archive/Sources/A.swift 'let value = 1'
if [ "$status" -eq 2 ]; then report ok; else report fail '검사할 import가 없는데 통과함'; fi

printf '통과 %d건, 실패 %d건\n' "$passed" "$failed"
[ "$failed" -eq 0 ]
