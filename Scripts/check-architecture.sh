#!/usr/bin/env bash
# 모듈 경계 검사. Swift 파일의 import 문을 폴더별 허용 표와 비교해, 어긴 줄을 모두 출력한다.
# 규칙의 근거는 ADR-0016·ADR-0019다. SwiftPM·Tuist는 같은 빌드에 있는 모듈의 import를 다 막지 못해서 따로 검사한다.
# 사용법: Scripts/check-architecture.sh [저장소 루트]
# 종료 코드: 0 통과, 1 위반 있음, 2 검사할 import가 없음(루트가 잘못됐을 때)
set -euo pipefail

cd "${1:-"$(dirname "${BASH_SOURCE[0]}")/.."}"

import_statement='^[[:space:]]*(@[A-Za-z_]+[[:space:]]+)*((public|package|internal|fileprivate|private)[[:space:]]+)?import[[:space:]]'

{
    find Shared MusicSearch -name '*.swift' \
        -not -path '*/.build/*' -not -path '*/Derived/*' -not -name Package.swift -not -name Project.swift -print0 |
        xargs -0 grep -nHE "$import_statement" /dev/null || true
} | awk '
# rule(폴더, 허용 모듈, 시스템 프레임워크 허용 여부, 허용 모듈에서 뺄 모듈). 먼저 적은 규칙이 이긴다.
# 폴더의 * 자리 이름(영역 또는 화면)이 허용 모듈의 <name>에 들어간다.
# Testing·XCTest는 시스템 프레임워크로 치지 않는다. 테스트 폴더의 규칙에만 TEST_FRAMEWORKS로 적는다.
function rule(folder, modules, system_frameworks, except) {
    rule_count++
    folders[rule_count] = folder
    allowed[rule_count] = modules
    system_allowed[rule_count] = system_frameworks
    excepted[rule_count] = except
}

BEGIN {
    ANY = ".*"
    NONE = "-"
    DOMAIN = "Shared[A-Za-z]+Domain"
    TESTING = "Shared[A-Za-z]+Testing"
    TEST_FRAMEWORKS = "Testing|XCTest"
    CORE_TEST = "Testing|Foundation|SharedCommonDomain|SharedArchiveDomain|Shared<name>Domain|Shared(Archive|Network|Time|<name>)Testing"
    FOUNDATION = "Foundation|FoundationEssentials|FoundationNetworking"
    SCREEN = "RIBs|" DOMAIN "|SharedFeature[A-Za-z]+Interface|SharedPresentation"
    IOS_SCREEN = SCREEN "|RIBsUIKit|MSDesignSystem"

    # Shared: 멀티플랫폼이라 시스템 프레임워크를 쓰지 않는다. Foundation은 Infrastructure와 테스트만 쓴다.
    # 조립 모듈은 Shared 모듈을 모두 알지만, 운영 코드에서 테스트 대역은 쓰지 않는다.
    rule("Shared/App/Sources/", "RIBs|Shared[A-Za-z]+", 0, TESTING)
    rule("Shared/App/Tests/", "RIBs|Shared[A-Za-z]+|Testing|Foundation")
    rule("Shared/Features/Common/Sources/", DOMAIN)
    rule("Shared/Features/Common/Testing/", "RIBs|" DOMAIN)
    # ViewState가 Interface에 있어 Interface도 SharedPresentation을 쓴다.
    rule("Shared/Features/*/Interface/", SCREEN)
    rule("Shared/Features/*/Sources/", SCREEN)
    rule("Shared/Features/*/Testing/", "RIBs|" DOMAIN "|SharedFeature<name>Interface|SharedPresentation")
    rule("Shared/Features/*/Tests/", SCREEN "|Testing|Foundation|SharedFeature<name>|" TESTING)
    # 영역 의존은 Common ← Archive ← 나머지 한 방향이다.
    rule("Shared/Core/Domain/Common/Sources/", NONE)
    rule("Shared/Core/Domain/Archive/Sources/", "SharedCommonDomain")
    rule("Shared/Core/Domain/*/Sources/", "SharedCommonDomain|SharedArchiveDomain")
    rule("Shared/Core/Domain/*/Tests/", CORE_TEST)
    rule("Shared/Core/Data/*/Sources/", "SharedCommonDomain|Shared<name>Domain")
    rule("Shared/Core/Data/*/Tests/", CORE_TEST "|Shared<name>Data")
    rule("Shared/Core/Infrastructure/Network/Sources/", FOUNDATION)
    rule("Shared/Core/Infrastructure/Time/Sources/", FOUNDATION "|SharedCommonDomain")
    rule("Shared/Core/Infrastructure/Backend/Sources/", FOUNDATION "|SharedCommonDomain|SharedNetworkInfrastructure")
    INFRASTRUCTURE = "Shared<name>Data|Shared(Network|Backend|Time)Infrastructure"
    rule("Shared/Core/Infrastructure/*/Sources/", FOUNDATION "|SharedCommonDomain|Shared<name>Domain|" INFRASTRUCTURE)
    rule("Shared/Core/Infrastructure/*/Tests/", CORE_TEST "|Shared<name>Infrastructure|" INFRASTRUCTURE)
    rule("Shared/Core/Testing/*/Sources/", DOMAIN "|Shared<name>Data|Shared(Network|Time)Infrastructure")

    # iOS: 앱(MusicSearch/App)만 모두 안다. 운영 코드에서 테스트 대역은 쓰지 않는다.
    rule("MusicSearch/App/Tests/", ANY, 1)
    # DEBUG 실행 인자로 넣는 목 기록(ArchiveItem.mocks)만 Example과 같은 대역을 쓴다.
    rule("MusicSearch/App/Sources/Debug/MockArchiveSeed.swift", "IOSPlatform|SharedArchive(Domain|Data|Testing)", 1)
    rule("MusicSearch/App/Sources/", ANY, 1, TEST_FRAMEWORKS "|MSTesting|" TESTING)
    rule("MusicSearch/Platform/Sources/", DOMAIN "|Shared[A-Za-z]+Data|SharedNetworkInfrastructure|MSDomain", 1)
    rule("MusicSearch/Platform/Tests/", DOMAIN "|Shared[A-Za-z]+Data|SharedNetworkInfrastructure|MSDomain|IOSPlatform|" TESTING "|" TEST_FRAMEWORKS, 1)
    # AppRoot가 요구하는 화면 팩토리(AppViewFactory)와 루트 뷰(RootViewControllable)를 구현하는 두 파일만 앱 계약을 안다.
    rule("MusicSearch/Screens/Sources/IOSViewFactory.swift", IOS_SCREEN "|SharedAppRoot", 1)
    rule("MusicSearch/Screens/Sources/Root/RootViewController.swift", IOS_SCREEN "|SharedAppRoot", 1)
    rule("MusicSearch/Screens/Sources/", IOS_SCREEN, 1)
    rule("MusicSearch/Screens/Tests/", IOS_SCREEN "|SharedAppRoot|IOSScreens|" TESTING "|" TEST_FRAMEWORKS, 1)
    rule("MusicSearch/Screens/Examples/Common/", NONE, 1)
    # Example은 대역을 꽂는다. 실제 구현은 디바운스를 재는 시계(SharedTimeInfrastructure)만 쓴다.
    rule("MusicSearch/Screens/Examples/*/", IOS_SCREEN "|IOSScreens|SharedFeature<name>|SharedTimeInfrastructure|" TESTING, 1)
    rule("MusicSearch/Core/DesignSystem/Sources/", NONE, 1)
    rule("MusicSearch/Core/DesignSystem/Tests/", "MSDesignSystem|" TEST_FRAMEWORKS, 1)
    rule("MusicSearch/Core/DesignSystem/Example/", "MSDesignSystem", 1)
    rule("MusicSearch/Core/Util/", NONE, 1)
    rule("MusicSearch/Core/Domain/Tests/", "MSDomain|MSTesting|MSUtil|" TEST_FRAMEWORKS, 1)
    rule("MusicSearch/Core/Domain/", "MSUtil|Foundation")
    rule("MusicSearch/Core/Infrastructure/*/Tests/", "MSDomain|MSUtil|MSInfrastructure|MSTesting|NetworkLayer|" TEST_FRAMEWORKS, 1)
    rule("MusicSearch/Core/Infrastructure/", "MSDomain|MSUtil|NetworkLayer", 1)
    rule("MusicSearch/Core/Testing/", "MSDomain|MSUtil|NetworkLayer", 1)
}

# 경로에 맞는 규칙 번호. 없으면 0. `*` 자리의 폴더 이름을 wildcard에 남긴다.
function rule_for(path,    i, parts, prefix, rest) {
    for (i = 1; i <= rule_count; i++) {
        wildcard = ""
        if (split(folders[i], parts, "*") == 1) {
            if (index(path, folders[i]) == 1) return i
            continue
        }
        prefix = parts[1]
        if (index(path, prefix) != 1) continue
        rest = substr(path, length(prefix) + 1)
        wildcard = substr(rest, 1, index(rest, "/") - 1)
        if (index(rest, wildcard parts[2]) == 1) return i
    }
    return 0
}

function is_system_framework(module) {
    return module !~ /^(Shared|MS|IOS)[A-Z]/ && module !~ /^(RIBs|RIBsUIKit|NetworkLayer|Kingfisher|Testing|XCTest)$/
}

{
    path = $0
    sub(/:.*/, "", path)
    line = substr($0, length(path) + 2)
    sub(/:.*/, "", line)
    module = substr($0, length(path) + length(line) + 3)
    match(module, /import[ \t]+/)
    module = substr(module, RSTART + RLENGTH)
    sub(/^(typealias|struct|class|enum|protocol|let|var|func)[ \t]+/, "", module)
    match(module, /^[A-Za-z_][A-Za-z0-9_]*/)
    module = substr(module, 1, RLENGTH)
    import_count++

    id = rule_for(path)
    if (id == 0) {
        printf "%s:%s: %s import를 판정할 규칙이 없음. 이 폴더의 규칙을 Scripts/check-architecture.sh에 더하세요\n", path, line, module
        violation_count++
        next
    }
    modules = allowed[id]
    gsub(/<name>/, wildcard, modules)
    is_excepted = excepted[id] != "" && module ~ ("^(" excepted[id] ")$")
    if (!is_excepted && module ~ ("^(" modules ")$")) next
    if (system_allowed[id] && is_system_framework(module)) next
    if (system_allowed[id]) modules = modules "|시스템 프레임워크"
    if (excepted[id] != "") modules = modules " (제외: " excepted[id] ")"
    printf "%s:%s: %s import 금지. 허용: %s\n", path, line, module, modules
    violation_count++
}

END {
    if (import_count == 0) {
        print "검사할 import가 없음. 저장소 루트를 확인하세요"
        exit 2
    }
    printf "import %d줄 검사, 위반 %d건\n", import_count, violation_count
    if (violation_count > 0) exit 1
}
'
