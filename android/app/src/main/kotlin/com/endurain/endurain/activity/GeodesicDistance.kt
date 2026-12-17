package com.endurain.endurain.activity

import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.atan
import kotlin.math.atan2
import kotlin.math.cos
import kotlin.math.sin
import kotlin.math.sqrt
import kotlin.math.tan

/**
 * Geodesic distance on the WGS-84 ellipsoid (Vincenty's inverse formula), the
 * distance the Dart `geoDistanceMeters` measures the track with and the server
 * measures an uploaded file with. The announcer counts distance with it, so a
 * spoken split covers the same distance as the split on screen.
 *
 * Same steps and constants as the Dart side (latlong2's `Vincenty`), pinned by
 * test/fixtures/geodesic_distance_vectors.json. [GeoDistance] stays the
 * spherical distance the auto-pause detector judges movement by.
 */
object GeodesicDistance {
    private const val EQUATOR_RADIUS = 6378137.0
    private const val POLAR_RADIUS = 6356752.314245
    private const val FLATTENING = 1 / 298.257223563
    private const val MAX_ITERATIONS = 200

    /**
     * Distance in metres between two WGS-84 coordinates.
     *
     * Only nearly antipodal points, which consecutive fixes never are, keep
     * the iteration from converging; they take its last estimate where the
     * Dart side throws, so a recording never fails on one.
     */
    fun meters(lat1: Double, lon1: Double, lat2: Double, lon2: Double): Double {
        val a = EQUATOR_RADIUS
        val b = POLAR_RADIUS
        val f = FLATTENING
        val l = radians(lon2) - radians(lon1)
        val u1 = atan((1 - f) * tan(radians(lat1)))
        val u2 = atan((1 - f) * tan(radians(lat2)))
        val sinU1 = sin(u1)
        val cosU1 = cos(u1)
        val sinU2 = sin(u2)
        val cosU2 = cos(u2)

        var lambda = l
        var lambdaP: Double
        var sinSigma: Double
        var cosSigma: Double
        var sigma: Double
        var cosSqAlpha: Double
        var cos2SigmaM: Double
        var iterationsLeft = MAX_ITERATIONS
        do {
            val sinLambda = sin(lambda)
            val cosLambda = cos(lambda)
            val east = cosU2 * sinLambda
            val north = cosU1 * sinU2 - sinU1 * cosU2 * cosLambda
            sinSigma = sqrt(east * east + north * north)
            if (sinSigma == 0.0) {
                return 0.0
            }
            cosSigma = sinU1 * sinU2 + cosU1 * cosU2 * cosLambda
            sigma = atan2(sinSigma, cosSigma)
            val sinAlpha = cosU1 * cosU2 * sinLambda / sinSigma
            cosSqAlpha = 1 - sinAlpha * sinAlpha
            cos2SigmaM = cosSigma - 2 * sinU1 * sinU2 / cosSqAlpha
            if (cos2SigmaM.isNaN()) {
                // Both points on the equator: cosSqAlpha is 0.
                cos2SigmaM = 0.0
            }
            val c = f / 16 * cosSqAlpha * (4 + f * (4 - 3 * cosSqAlpha))
            lambdaP = lambda
            lambda = l + (1 - c) * f * sinAlpha *
                (sigma + c * sinSigma * (cos2SigmaM + c * cosSigma * (-1 + 2 * cos2SigmaM * cos2SigmaM)))
        } while (abs(lambda - lambdaP) > 1e-12 && --iterationsLeft > 0)

        val uSq = cosSqAlpha * (a * a - b * b) / (b * b)
        val bigA = 1 + uSq / 16384 * (4096 + uSq * (-768 + uSq * (320 - 175 * uSq)))
        val bigB = uSq / 1024 * (256 + uSq * (-128 + uSq * (74 - 47 * uSq)))
        val deltaSigma = bigB * sinSigma * (
            cos2SigmaM + bigB / 4 * (
                cosSigma * (-1 + 2 * cos2SigmaM * cos2SigmaM) -
                    bigB / 6 * cos2SigmaM * (-3 + 4 * sinSigma * sinSigma) *
                    (-3 + 4 * cos2SigmaM * cos2SigmaM)
                )
            )
        return b * bigA * (sigma - deltaSigma)
    }

    /** Degrees to radians the way latlong2 converts them, for identical results. */
    private fun radians(degrees: Double): Double = degrees * (PI / 180.0)
}
