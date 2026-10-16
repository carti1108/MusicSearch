// API 계층: Controller, 요청/응답 DTO, 에러 응답 변환 (ADR-0002)
// 도메인만 알고 어댑터(infrastructure)는 모른다. Spring Web은 Controller를 만드는 Phase 5에서 추가한다
plugins {
    kotlin("jvm")
}

dependencies {
    implementation(project(":domain"))

    testImplementation("org.jetbrains.kotlin:kotlin-test-junit5")
    testImplementation("org.junit.jupiter:junit-jupiter")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}
