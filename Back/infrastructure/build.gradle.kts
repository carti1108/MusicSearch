// 어댑터: 외부 API, 캐시, (추후) DB. 도메인 포트를 구현한다 (ADR-0002)
plugins {
    kotlin("jvm")
    kotlin("plugin.spring")
}

dependencies {
    implementation(project(":domain"))

    implementation("org.springframework.boot:spring-boot-starter")
    implementation("org.springframework.boot:spring-boot-starter-json")
    implementation("org.springframework.boot:spring-boot-starter-validation")
    // 응답 캐시 (ADR-0017). 버전은 Spring Boot BOM이 관리한다
    implementation("com.github.ben-manes.caffeine:caffeine")
    implementation("org.springframework:spring-web")
    implementation("org.jetbrains.kotlin:kotlin-reflect")
    implementation("com.fasterxml.jackson.module:jackson-module-kotlin")
    // 카탈로그 저장소 (REC-001). Spring Boot BOM이 관리하지 않아 버전을 적는다
    implementation("org.xerial:sqlite-jdbc:3.46.1.3")

    testImplementation("org.springframework.boot:spring-boot-starter-test")
    testImplementation("org.jetbrains.kotlin:kotlin-test-junit5")
    testImplementation("io.mockk:mockk:1.13.13")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}
