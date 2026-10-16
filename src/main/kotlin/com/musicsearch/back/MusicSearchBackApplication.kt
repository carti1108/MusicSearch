package com.musicsearch.back

import org.springframework.boot.autoconfigure.SpringBootApplication
import org.springframework.boot.context.properties.ConfigurationPropertiesScan
import org.springframework.boot.runApplication

@SpringBootApplication
@ConfigurationPropertiesScan
class MusicSearchBackApplication

fun main(args: Array<String>) {
    runApplication<MusicSearchBackApplication>(*args)
}
