// 도메인: 모델, 포트, UseCase, 도메인 에러 (ADR-0002)
// Spring, RestClient, 캐시 라이브러리, Jackson 등 프레임워크와 외부 라이브러리를 의존하지 않는다
plugins {
    kotlin("jvm")
}

dependencies {
    testImplementation("org.jetbrains.kotlin:kotlin-test-junit5")
    testImplementation("org.junit.jupiter:junit-jupiter")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}
