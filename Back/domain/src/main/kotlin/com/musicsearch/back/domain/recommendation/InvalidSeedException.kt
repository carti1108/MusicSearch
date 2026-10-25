package com.musicsearch.back.domain.recommendation

/** 디깅 시드의 곡명이나 아티스트가 공백 (REC-001 4절, API는 INVALID_REQUEST) */
class InvalidSeedException(message: String) : RuntimeException(message)
