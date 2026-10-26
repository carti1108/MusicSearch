package com.musicsearch.back.infrastructure.table

import com.fasterxml.jackson.databind.ObjectMapper
import org.springframework.core.io.DefaultResourceLoader
import java.nio.file.Files
import java.nio.file.Path

/**
 * 추천 표 파일(JSON) 읽기 (REC-001). 표는 코드가 아닌 데이터라 코드 변경 없이 고칠 수 있다.
 *
 * 위치는 `classpath:...` 또는 파일 경로. 읽기 실패와 형식 오류는 위치를 담은 [IllegalStateException]이라 서버 기동이 실패한다.
 */
object TableFiles {
    private const val CLASSPATH_PREFIX = "classpath:"
    private val loader = DefaultResourceLoader()

    fun <T> read(location: String, type: Class<T>, objectMapper: ObjectMapper): T = try {
        val bytes = if (location.startsWith(CLASSPATH_PREFIX)) {
            loader.getResource(location).inputStream.use { it.readBytes() }
        } else {
            Files.readAllBytes(Path.of(location))
        }
        objectMapper.readValue(bytes, type)
    } catch (e: Exception) {
        throw IllegalStateException("추천 표 파일을 읽을 수 없음: $location (${e.message})", e)
    }
}
