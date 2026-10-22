package com.musicsearch.back.domain.curation

import java.math.BigDecimal
import java.math.RoundingMode

/**
 * 검증과 격자화를 통과한 좌표 (WTR-006). 이 타입의 값은 항상 범위 안이고 소수점 2자리다.
 *
 * - 반올림은 십진 표기 문자열 기준 `HALF_UP` (`37.565 -> 37.57`, 음수도 대칭 `-37.565 -> -37.57`)
 * - 표기는 항상 소수점 2자리 (`37.5 -> 37.50`), `-0.00`은 `0.00`
 */
class GridCoordinate private constructor(
    private val latitude: BigDecimal,
    private val longitude: BigDecimal,
) {
    /** 외부 API 호출에 쓰는 격자 위도 */
    val latitudeValue: Double get() = latitude.toDouble()

    /** 외부 API 호출에 쓰는 격자 경도 */
    val longitudeValue: Double get() = longitude.toDouble()

    /** 캐시 키 등에 쓰는 고정 표기 (예: "37.57:126.98") */
    fun cacheKey(): String = "${latitude.toPlainString()}:${longitude.toPlainString()}"

    override fun equals(other: Any?): Boolean = other is GridCoordinate && cacheKey() == other.cacheKey()

    override fun hashCode(): Int = cacheKey().hashCode()

    override fun toString(): String = "GridCoordinate(${cacheKey()})"

    companion object {
        private const val SCALE = 2
        private val LATITUDE_RANGE = -90.0..90.0
        private val LONGITUDE_RANGE = -180.0..180.0

        /** @throws InvalidCoordinateException 범위 밖이거나 NaN, 무한대일 때 */
        fun of(latitude: Double, longitude: Double): GridCoordinate {
            validate("latitude", latitude, LATITUDE_RANGE)
            validate("longitude", longitude, LONGITUDE_RANGE)
            return GridCoordinate(round(latitude), round(longitude))
        }

        private fun validate(field: String, value: Double, range: ClosedFloatingPointRange<Double>) {
            // NaN은 어떤 비교도 false라서 범위 검사만으로는 걸러지지 않는다
            if (!value.isFinite() || value !in range) throw InvalidCoordinateException(field, value)
        }

        // BigDecimal.valueOf는 Double을 사람이 읽는 십진 문자열로 바꾼 뒤 만든다 (37.565 -> "37.565")
        private fun round(value: Double): BigDecimal {
            val rounded = BigDecimal.valueOf(value).setScale(SCALE, RoundingMode.HALF_UP)
            return if (rounded.signum() == 0) BigDecimal.ZERO.setScale(SCALE) else rounded
        }
    }
}
