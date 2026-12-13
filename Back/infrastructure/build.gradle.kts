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
    // 장르 사전 가져오기: MusicBrainz 덤프(tar.bz2)를 받으며 읽는다 (ADR-0021). BOM이 관리하지 않아 버전을 적는다
    implementation("org.apache.commons:commons-compress:1.27.1")

    testImplementation("org.springframework.boot:spring-boot-starter-test")
    testImplementation("org.jetbrains.kotlin:kotlin-test-junit5")
    testImplementation("io.mockk:mockk:1.13.13")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}

// 장르 사전 가져오기 도구 (ADR-0021). 손으로 실행한다: 받기(fetchGenreSources) → 만들기(buildGenreTaxonomy) → 지도 좌표(buildGenreLayout, ADR-0023)
val genreDataDir = rootProject.layout.projectDirectory.dir("data/genre-taxonomy").asFile.path
val genreTaxonomyFile = rootProject.layout.projectDirectory.file("app/src/main/resources/recommendation/genre-taxonomy.json").asFile.path
val genreSeedArtistsFile = rootProject.layout.projectDirectory.file("app/src/main/resources/recommendation/seed-artists.json").asFile.path
val genreLayoutFile = rootProject.layout.projectDirectory.file("app/src/main/resources/recommendation/genre-layout.json").asFile.path
val genreImportMain = "com.musicsearch.back.infrastructure.taxonomy.GenreTaxonomyImportKt"

tasks.register<JavaExec>("fetchGenreSources") {
    group = "genre taxonomy"
    description = "MusicBrainz 장르 목록과 Wikidata 관계를 data/genre-taxonomy에 저장한다"
    classpath = sourceSets["main"].runtimeClasspath
    mainClass.set(genreImportMain)
    args("fetch", genreDataDir)
}

tasks.register<JavaExec>("buildGenreTaxonomy") {
    group = "genre taxonomy"
    description = "저장된 출처와 보정 파일로 genre-taxonomy.json을 만든다"
    classpath = sourceSets["main"].runtimeClasspath
    mainClass.set(genreImportMain)
    args("build", genreDataDir, genreTaxonomyFile)
}
tasks.register<JavaExec>("buildGenreLayout") {
    group = "genre taxonomy"
    description = "장르 사전과 가수 사전으로 지도 좌표(t-SNE)를 계산해 genre-layout.json을 만든다 (ADR-0023)"
    classpath = sourceSets["main"].runtimeClasspath
    mainClass.set(genreImportMain)
    maxHeapSize = "2g"
    args("layout", genreTaxonomyFile, genreSeedArtistsFile, genreLayoutFile)
}

tasks.register<JavaExec>("fetchMusicBrainzRelations") {
    group = "genre taxonomy"
    description = "MusicBrainz 전체 덤프에서 장르 관계를 뽑아 data/genre-taxonomy에 저장한다 (2~3GB 내려받음)"
    classpath = sourceSets["main"].runtimeClasspath
    mainClass.set(genreImportMain)
    args("fetch-dump", genreDataDir)
}

tasks.register<JavaExec>("fetchWikipediaInfoboxes") {
    group = "genre taxonomy"
    description = "영어 Wikipedia 장르 정보 상자의 뿌리·하위·파생·융합 장르를 data/genre-taxonomy에 저장한다"
    classpath = sourceSets["main"].runtimeClasspath
    mainClass.set(genreImportMain)
    args("fetch-wikipedia", genreDataDir)
}
