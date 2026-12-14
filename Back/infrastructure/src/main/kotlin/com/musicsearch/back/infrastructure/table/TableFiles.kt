package com.musicsearch.back.infrastructure.table

import com.fasterxml.jackson.databind.DeserializationFeature
import com.fasterxml.jackson.databind.ObjectMapper
import org.springframework.core.io.DefaultResourceLoader
import java.nio.file.Files
import java.nio.file.Path

/**
 * 추천 표 파일(JSON) 읽기 (REC-001). 표는 코드가 아닌 데이터라 코드 변경 없이 고칠 수 있다.
 *
 * 위치는 `classpath:...` 또는 파일 경로. 읽기 실패와 형식 오류는 위치를 담은 [IllegalStateException]이라 서버 기동이 실패한다.
 * 모르는 키(오타)도 형식 오류로 본다. 키 오타로 표가 조용히 비는 것을 막기 위해서다.
 */
object TableFiles {
    private const val CLASSPATH_PREFIX = "classpath:"
    private val loader = DefaultResourceLoader()

    fun <T> read(location: String, type: Class<T>, objectMapper: ObjectMapper): T = try {
        val bytes = readBytes(location)
        objectMapper.copy().enable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES).readValue(bytes, type)
    } catch (e: Exception) {
        throw IllegalStateException("추천 표 파일을 읽을 수 없음: $location (${e.message})", e)
    }

    /** 표 파일 내용 그대로. 읽기 실패는 [java.io.IOException] */
    fun readBytes(location: String): ByteArray = if (location.startsWith(CLASSPATH_PREFIX)) {
        loader.getResource(location).inputStream.use { it.readBytes() }
    } else {
        Files.readAllBytes(Path.of(location))
    }
}
