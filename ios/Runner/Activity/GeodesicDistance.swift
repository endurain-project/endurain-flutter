import Foundation

/// Geodesic distance on the WGS-84 ellipsoid (Vincenty's inverse formula), the
/// distance the Dart `geoDistanceMeters` measures the track with and the server
/// measures an uploaded file with. The announcer counts distance with it, so a
/// spoken split covers the same distance as the split on screen.
///
/// Same steps and constants as the Dart side (latlong2's `Vincenty`) and the
/// Android `GeodesicDistance`, pinned by
/// test/fixtures/geodesic_distance_vectors.json.
/// `MovementAutoPauseDetector.haversineMeters` stays the spherical distance
/// the auto-pause detector judges movement by.
enum GeodesicDistance {
    private static let equatorRadius = 6378137.0
    private static let polarRadius = 6356752.314245
    private static let flattening = 1 / 298.257223563
    private static let maxIterations = 200

    /// Distance in metres between two WGS-84 coordinates.
    ///
    /// Only nearly antipodal points, which consecutive fixes never are, keep
    /// the iteration from converging; they take its last estimate where the
    /// Dart side throws, so a recording never fails on one.
    static func meters(lat1: Double, lon1: Double, lat2: Double, lon2: Double) -> Double {
        let a = equatorRadius
        let b = polarRadius
        let f = flattening
        let l = radians(lon2) - radians(lon1)
        let u1 = atan((1 - f) * tan(radians(lat1)))
        let u2 = atan((1 - f) * tan(radians(lat2)))
        let sinU1 = sin(u1)
        let cosU1 = cos(u1)
        let sinU2 = sin(u2)
        let cosU2 = cos(u2)

        var lambda = l
        var lambdaP: Double
        var sinSigma: Double
        var cosSigma: Double
        var sigma: Double
        var cosSqAlpha: Double
        var cos2SigmaM: Double
        var iterationsLeft = maxIterations
        repeat {
            let sinLambda = sin(lambda)
            let cosLambda = cos(lambda)
            let east = cosU2 * sinLambda
            let north = cosU1 * sinU2 - sinU1 * cosU2 * cosLambda
            sinSigma = (east * east + north * north).squareRoot()
            if sinSigma == 0 {
                return 0
            }
            cosSigma = sinU1 * sinU2 + cosU1 * cosU2 * cosLambda
            sigma = atan2(sinSigma, cosSigma)
            let sinAlpha = cosU1 * cosU2 * sinLambda / sinSigma
            cosSqAlpha = 1 - sinAlpha * sinAlpha
            cos2SigmaM = cosSigma - 2 * sinU1 * sinU2 / cosSqAlpha
            if cos2SigmaM.isNaN {
                // Both points on the equator: cosSqAlpha is 0.
                cos2SigmaM = 0
            }
            let c = f / 16 * cosSqAlpha * (4 + f * (4 - 3 * cosSqAlpha))
            lambdaP = lambda
            let inner = cos2SigmaM + c * cosSigma * (-1 + 2 * cos2SigmaM * cos2SigmaM)
            lambda = l + (1 - c) * f * sinAlpha * (sigma + c * sinSigma * inner)
            iterationsLeft -= 1
        } while abs(lambda - lambdaP) > 1e-12 && iterationsLeft > 0

        let uSq = cosSqAlpha * (a * a - b * b) / (b * b)
        let bigA = 1 + uSq / 16384 * (4096 + uSq * (-768 + uSq * (320 - 175 * uSq)))
        let bigB = uSq / 1024 * (256 + uSq * (-128 + uSq * (74 - 47 * uSq)))
        let deltaSigma = bigB * sinSigma * (
            cos2SigmaM + bigB / 4 * (
                cosSigma * (-1 + 2 * cos2SigmaM * cos2SigmaM)
                    - bigB / 6 * cos2SigmaM * (-3 + 4 * sinSigma * sinSigma)
                    * (-3 + 4 * cos2SigmaM * cos2SigmaM)
            )
        )
        return b * bigA * (sigma - deltaSigma)
    }

    /// Degrees to radians the way latlong2 converts them, for identical results.
    private static func radians(_ degrees: Double) -> Double {
        return degrees * (Double.pi / 180.0)
    }
}
