import Foundation

public struct GeoCoordinate: Codable, Equatable, Hashable, Sendable {
    public var lat: Double
    public var lon: Double

    public init(lat: Double, lon: Double) {
        self.lat = lat
        self.lon = lon
    }
}

/// Right-handed local 3D coordinate in meters matching ARKit / SceneKit (`+X` East, `-Z` North).
public struct HarborMeterPoint: Codable, Equatable, Hashable, Sendable {
    public var x: Double // East (+) / West (-) in meters
    public var z: Double // South (+) / North (-) in meters

    public init(x: Double, z: Double) {
        self.x = x
        self.z = z
    }

    public var distanceFromOriginMeters: Double {
        hypot(x, z)
    }

    public func distance(to other: HarborMeterPoint) -> Double {
        hypot(other.x - x, other.z - z)
    }
}

/// Closest Point of Approach (CPA) collision prediction result between two moving vessels.
public struct CPAResult: Equatable, Sendable {
    public let vesselAId: UUID
    public let vesselBId: UUID
    public let timeToCPASeconds: Double
    public let distanceAtCPAMeters: Double
    public let cpaMidpoint: HarborMeterPoint

    public init(
        vesselAId: UUID,
        vesselBId: UUID,
        timeToCPASeconds: Double,
        distanceAtCPAMeters: Double,
        cpaMidpoint: HarborMeterPoint
    ) {
        self.vesselAId = vesselAId
        self.vesselBId = vesselBId
        self.timeToCPASeconds = timeToCPASeconds
        self.distanceAtCPAMeters = distanceAtCPAMeters
        self.cpaMidpoint = cpaMidpoint
    }
}

/// Pure Swift geospatial math engine ported directly from Baseem's 2018 `logreader/lib.js`,
/// extended with Modern ENU tangent-plane projection and maritime CPA/TCPA collision math.
public enum GeospatialMath {
    public static let wgs84EquatorialRadiusMeters: Double = 6_378_137.0
    public static let meanEarthRadiusMiles: Double = 3_960.0
    public static let metersPerKnotSecond: Double = 0.514444

    public enum ProjectionMode: String, Codable, CaseIterable, Sendable {
        case legacyMercator2018 = "2018 Mercator"
        case modernENU = "Modern ENU"
    }

    public static func degreesToRadians(_ deg: Double) -> Double {
        (deg * .pi) / 180.0
    }

    public static func radiansToDegrees(_ rad: Double) -> Double {
        (rad * 180.0) / .pi
    }

    /// Original 2018 `_latLongToMerc` Spherical Mercator (EPSG:3857) projection in meters.
    public static func latLonToMercator(lat: Double, lon: Double) -> (x: Double, y: Double) {
        let clampedLat = max(-85.0, min(85.0, lat))
        let lonRad = degreesToRadians(lon)
        let latRad = degreesToRadians(clampedLat)
        let x = wgs84EquatorialRadiusMeters * lonRad
        let y = wgs84EquatorialRadiusMeters * log(tan(.pi / 4.0 + latRad / 2.0))
        return (x, y)
    }

    /// Original 2018 `transformPointToAR`: projects observer & target via Spherical Mercator
    /// and negates North (`Δy`) into `-Z` so True North aligns with ARKit's forward camera ray.
    public static func transformPointToAR(
        target: GeoCoordinate,
        observer: GeoCoordinate
    ) -> HarborMeterPoint {
        let objMerc = latLonToMercator(lat: target.lat, lon: target.lon)
        let devMerc = latLonToMercator(lat: observer.lat, lon: observer.lon)
        let deltaX = objMerc.x - devMerc.x
        let deltaY = objMerc.y - devMerc.y
        return HarborMeterPoint(x: deltaX, z: -deltaY)
    }

    /// Modern local East-North-Up (ENU) tangent-plane projection removing Mercator `sec(φ)` scale stretch.
    public static func transformPointToENU(
        target: GeoCoordinate,
        observer: GeoCoordinate
    ) -> HarborMeterPoint {
        let dLat = degreesToRadians(target.lat - observer.lat)
        let dLon = degreesToRadians(target.lon - observer.lon)
        let meanLat = degreesToRadians((target.lat + observer.lat) * 0.5)
        let eastMeters = wgs84EquatorialRadiusMeters * dLon * cos(meanLat)
        let northMeters = wgs84EquatorialRadiusMeters * dLat
        return HarborMeterPoint(x: eastMeters, z: -northMeters)
    }

    /// Inverse local ENU meter offset back to WGS84 latitude/longitude around a harbor origin.
    public static func meterPointToCoordinate(
        point: HarborMeterPoint,
        origin: GeoCoordinate
    ) -> GeoCoordinate {
        let northMeters = -point.z
        let eastMeters = point.x
        let dLat = radiansToDegrees(northMeters / wgs84EquatorialRadiusMeters)
        let cosLat = max(0.15, cos(degreesToRadians(origin.lat)))
        let dLon = radiansToDegrees(eastMeters / (wgs84EquatorialRadiusMeters * cosLat))
        return GeoCoordinate(lat: origin.lat + dLat, lon: origin.lon + dLon)
    }

    /// Haversine great-circle distance in statute miles (matching 2018 `howFarAway` in `lib.js`).
    public static func haversineMiles(from a: GeoCoordinate, to b: GeoCoordinate) -> Double {
        let dLat = degreesToRadians(b.lat - a.lat)
        let dLon = degreesToRadians(b.lon - a.lon)
        let lat1 = degreesToRadians(a.lat)
        let lat2 = degreesToRadians(b.lat)

        let sinHalfLat = sin(dLat * 0.5)
        let sinHalfLon = sin(dLon * 0.5)
        let h = sinHalfLat * sinHalfLat + cos(lat1) * cos(lat2) * sinHalfLon * sinHalfLon
        let c = 2.0 * atan2(sqrt(h), sqrt(max(0.0, 1.0 - h)))
        return meanEarthRadiusMiles * c
    }

    /// Forward compass bearing in degrees `[0, 360)` from `origin` to `target`.
    public static func bearingDegrees(from origin: HarborMeterPoint, to target: HarborMeterPoint) -> Double {
        let dx = target.x - origin.x
        let north = -(target.z - origin.z)
        let rad = atan2(dx, north)
        let deg = radiansToDegrees(rad).truncatingRemainder(dividingBy: 360.0)
        return deg < 0 ? deg + 360.0 : deg
    }

    /// 16-wind compass rose label matching 2018 `toCompass` in `lib.js`.
    public static func toCompass16(_ degrees: Double) -> String {
        let normalized = ((degrees.truncatingRemainder(dividingBy: 360.0)) + 360.0)
            .truncatingRemainder(dividingBy: 360.0)
        let winds = [
            "N", "NNE", "NE", "ENE",
            "E", "ESE", "SE", "SSE",
            "S", "SSW", "SW", "WSW",
            "W", "WNW", "NW", "NNW"
        ]
        let idx = Int(((normalized / 22.5) + 0.5).rounded(.down)) % 16
        return winds[idx]
    }

    /// Velocity vector `(vx, vz)` in meters/second for a given heading (`0°` = North `-Z`, `90°` = East `+X`) and speed in knots.
    public static func velocityMetersPerSecond(headingDegrees: Double, speedKnots: Double, worldScale: Double = 1.0) -> (vx: Double, vz: Double) {
        let rad = degreesToRadians(headingDegrees)
        let speed = speedKnots * metersPerKnotSecond * worldScale
        return (vx: sin(rad) * speed, vz: -cos(rad) * speed)
    }

    /// Computes Closest Point of Approach (CPA) and Time to CPA (TCPA) between two moving vessels.
    public static func computeCPA(
        idA: UUID,
        posA: HarborMeterPoint,
        velA: (vx: Double, vz: Double),
        idB: UUID,
        posB: HarborMeterPoint,
        velB: (vx: Double, vz: Double),
        horizonSeconds: Double = 90.0
    ) -> CPAResult? {
        let rx = posB.x - posA.x
        let rz = posB.z - posA.z
        let rvx = velB.vx - velA.vx
        let rvz = velB.vz - velA.vz

        let relSpeedSq = rvx * rvx + rvz * rvz
        guard relSpeedSq > 0.001 else { return nil }

        // Minimize |r + v * t|^2 -> t_cpa = -(r · v) / |v|^2
        let dot = rx * rvx + rz * rvz
        let tcpa = -dot / relSpeedSq
        guard tcpa > 0.2, tcpa <= horizonSeconds else { return nil }

        let axAtCpa = posA.x + velA.vx * tcpa
        let azAtCpa = posA.z + velA.vz * tcpa
        let bxAtCpa = posB.x + velB.vx * tcpa
        let bzAtCpa = posB.z + velB.vz * tcpa

        let dist = hypot(bxAtCpa - axAtCpa, bzAtCpa - azAtCpa)
        let mid = HarborMeterPoint(x: (axAtCpa + bxAtCpa) * 0.5, z: (azAtCpa + bzAtCpa) * 0.5)

        return CPAResult(
            vesselAId: idA,
            vesselBId: idB,
            timeToCPASeconds: tcpa,
            distanceAtCPAMeters: dist,
            cpaMidpoint: mid
        )
    }
}
