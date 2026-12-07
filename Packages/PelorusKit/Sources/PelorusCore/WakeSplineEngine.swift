import Foundation

// MARK: - Triple-Redundant Berth Emblems & Wake Patterns (Accessibility + Zero-Text Clarity)

public enum WakeDashStyle: String, Codable, Equatable, Sendable {
    case solid
    case longDash
    case dotted
    case chevron
}

extension DockCategory {
    /// Universal geometric emblem painted on piers and ship foredecks so pre-literate 5-year-olds
    /// and colorblind players match vessels effortlessly without reading text.
    public var emblemGlyph: String {
        switch self {
        case .passenger: return "●"
        case .cargo: return "▲"
        case .research: return "■"
        case .service: return "✚"
        }
    }

    public var shapeSpokenName: String {
        switch self {
        case .passenger: return "Circle"
        case .cargo: return "Triangle"
        case .research: return "Square"
        case .service: return "Cross"
        }
    }

    public var wakeDashStyle: WakeDashStyle {
        switch self {
        case .passenger: return .solid
        case .cargo: return .longDash
        case .research: return .dotted
        case .service: return .chevron
        }
    }
}

// MARK: - Displacement-Driven Vessel Inertia Profile

public struct VesselHandlingProfile: Codable, Equatable, Sendable {
    public let maxTurnRateDegPerSec: Double
    public let cruiseSpeedKnots: Double
    public let yieldHalfAheadFactor: Double
    public let minimumTurnRadiusMeters: Double
    public let canTowDistressedCraft: Bool

    public static func profile(for spec: VesselSpec) -> VesselHandlingProfile {
        switch spec.archetype {
        case .tugboat, .coastGuardCutter:
            return VesselHandlingProfile(
                maxTurnRateDegPerSec: 96.0,
                cruiseSpeedKnots: min(18.0, max(12.5, spec.maxSpeedKnots * 0.65)),
                yieldHalfAheadFactor: 0.40,
                minimumTurnRadiusMeters: 10.0,
                canTowDistressedCraft: true
            )
        case .ferry, .fishingBoat, .sailboat, .voyagingCanoe:
            return VesselHandlingProfile(
                maxTurnRateDegPerSec: 56.0,
                cruiseSpeedKnots: min(14.0, max(8.5, spec.maxSpeedKnots * 0.56)),
                yieldHalfAheadFactor: 0.38,
                minimumTurnRadiusMeters: 16.0,
                canTowDistressedCraft: false
            )
        case .researchVessel, .submarine, .ghostSchooner:
            return VesselHandlingProfile(
                maxTurnRateDegPerSec: 44.0,
                cruiseSpeedKnots: min(13.0, max(8.0, spec.maxSpeedKnots * 0.52)),
                yieldHalfAheadFactor: 0.38,
                minimumTurnRadiusMeters: 22.0,
                canTowDistressedCraft: false
            )
        case .containerShip, .cruiseShip, .tanker, .icebreaker:
            return VesselHandlingProfile(
                maxTurnRateDegPerSec: 26.0,
                cruiseSpeedKnots: min(11.5, max(7.5, spec.maxSpeedKnots * 0.50)),
                yieldHalfAheadFactor: 0.42,
                minimumTurnRadiusMeters: 34.0,
                canTowDistressedCraft: false
            )
        case .ultraContainer, .aircraftCarrier:
            return VesselHandlingProfile(
                maxTurnRateDegPerSec: 15.5,
                cruiseSpeedKnots: 8.8,
                yieldHalfAheadFactor: 0.45,
                minimumTurnRadiusMeters: 48.0,
                canTowDistressedCraft: false
            )
        case .shipwreck:
            return VesselHandlingProfile(
                maxTurnRateDegPerSec: 0.0,
                cruiseSpeedKnots: 0.0,
                yieldHalfAheadFactor: 0.0,
                minimumTurnRadiusMeters: 0.0,
                canTowDistressedCraft: false
            )
        }
    }
}

// MARK: - Catmull-Rom / Bezier Wake Spline Authoring & Island-Avoidance Solver

public enum WakeSplineEngine {

    /// Fits a smooth, tremor-forgiving, island-repelled wake waypoint chain from raw finger-dragged points.
    public static func buildWakeWaypoints(
        start: HarborMeterPoint,
        rawInputPoints: [HarborMeterPoint],
        destinationOverride: HarborMeterPoint? = nil,
        islands: [IslandLandmass],
        sampleSpacingMeters: Double = 11.0
    ) -> [HarborMeterPoint] {
        var anchors: [HarborMeterPoint] = [start]
        let minRawStep = 7.0

        for pt in rawInputPoints {
            let clamped = clampToHarborBasin(pt)
            if let last = anchors.last, last.distance(to: clamped) >= minRawStep {
                anchors.append(repelFromIslands(clamped, islands: islands, clearanceMeters: 13.5))
            }
        }

        if let dest = destinationOverride {
            let cleanDest = clampToHarborBasin(dest)
            if let last = anchors.last, last.distance(to: cleanDest) < 3.0 {
                anchors[anchors.count - 1] = cleanDest
            } else {
                anchors.append(cleanDest)
            }
        } else if let finalRaw = rawInputPoints.last {
            let cleanFinal = repelFromIslands(clampToHarborBasin(finalRaw), islands: islands, clearanceMeters: 13.5)
            if let last = anchors.last, last.distance(to: cleanFinal) >= 2.0 {
                anchors.append(cleanFinal)
            }
        }

        guard anchors.count >= 2 else { return [] }

        // Low-pass smooth interior anchors so bus/commuter finger tremor becomes a graceful wake
        if anchors.count >= 4 {
            var smoothed = anchors
            for i in 1..<(anchors.count - 1) {
                let avgX = 0.25 * anchors[i - 1].x + 0.50 * anchors[i].x + 0.25 * anchors[i + 1].x
                let avgZ = 0.25 * anchors[i - 1].z + 0.50 * anchors[i].z + 0.25 * anchors[i + 1].z
                smoothed[i] = repelFromIslands(
                    HarborMeterPoint(x: avgX, z: avgZ),
                    islands: islands,
                    clearanceMeters: 13.5
                )
            }
            anchors = smoothed
        }

        // Subdivide via centripetal Catmull-Rom interpolation
        var dense: [HarborMeterPoint] = []
        for i in 0..<(anchors.count - 1) {
            let p0 = anchors[max(0, i - 1)]
            let p1 = anchors[i]
            let p2 = anchors[i + 1]
            let p3 = anchors[min(anchors.count - 1, i + 2)]

            let segDist = p1.distance(to: p2)
            let steps = max(2, Int(ceil(segDist / max(3.5, sampleSpacingMeters * 0.5))))
            for s in 1...steps {
                let t = Double(s) / Double(steps)
                let pt = catmullRom(p0: p0, p1: p1, p2: p2, p3: p3, t: t)
                let safePt = (i == anchors.count - 2 && s == steps && destinationOverride != nil)
                    ? pt
                    : repelFromIslands(pt, islands: islands, clearanceMeters: 12.5)
                dense.append(safePt)
            }
        }

        // Resample to uniform spacing so wake ribbons and ship lookahead behave consistently
        var resampled: [HarborMeterPoint] = []
        var cursor = start
        for candidate in dense {
            if cursor.distance(to: candidate) >= sampleSpacingMeters {
                resampled.append(candidate)
                cursor = candidate
            }
        }
        if let finalTarget = dense.last {
            if let last = resampled.last {
                if last.distance(to: finalTarget) >= 2.0 {
                    resampled.append(finalTarget)
                } else {
                    resampled[resampled.count - 1] = finalTarget
                }
            } else {
                resampled.append(finalTarget)
            }
        }
        return resampled
    }

    /// Generates an automatic, island-avoiding curved wake for Two-Tap Assistive / Switch Control routing!
    public static func buildAutoAssistSpline(
        from start: HarborMeterPoint,
        to destination: HarborMeterPoint,
        islands: [IslandLandmass]
    ) -> [HarborMeterPoint] {
        var controlPoints: [HarborMeterPoint] = []
        let mid = HarborMeterPoint(x: (start.x + destination.x) * 0.5, z: (start.z + destination.z) * 0.5)

        // Check if straight segment clips any island surf ring; if so, bend cleanly around the nearer flank
        var deflectedMid = mid
        let dx = destination.x - start.x
        let dz = destination.z - start.z
        let segLenSq = max(1.0, dx * dx + dz * dz)

        for island in islands {
            let safeR = island.radiusMeters + 24.0
            let tProj = max(0.0, min(1.0, ((island.center.x - start.x) * dx + (island.center.z - start.z) * dz) / segLenSq))
            let closest = HarborMeterPoint(x: start.x + tProj * dx, z: start.z + tProj * dz)
            let dist = closest.distance(to: island.center)
            if dist < safeR {
                let perpLen = max(0.001, hypot(-dz, dx))
                let nx = -dz / perpLen
                let nz = dx / perpLen
                let optionA = HarborMeterPoint(x: island.center.x + nx * (safeR + 12.0), z: island.center.z + nz * (safeR + 12.0))
                let optionB = HarborMeterPoint(x: island.center.x - nx * (safeR + 12.0), z: island.center.z - nz * (safeR + 12.0))
                deflectedMid = (optionA.distanceFromOriginMeters <= optionB.distanceFromOriginMeters) ? optionA : optionB
                break
            }
        }

        controlPoints.append(deflectedMid)
        return buildWakeWaypoints(
            start: start,
            rawInputPoints: controlPoints,
            destinationOverride: destination,
            islands: islands,
            sampleSpacingMeters: 11.0
        )
    }

    private static func catmullRom(
        p0: HarborMeterPoint,
        p1: HarborMeterPoint,
        p2: HarborMeterPoint,
        p3: HarborMeterPoint,
        t: Double
    ) -> HarborMeterPoint {
        let t2 = t * t
        let t3 = t2 * t
        let x = 0.5 * (
            (2.0 * p1.x) +
            (-p0.x + p2.x) * t +
            (2.0 * p0.x - 5.0 * p1.x + 4.0 * p2.x - p3.x) * t2 +
            (-p0.x + 3.0 * p1.x - 3.0 * p2.x + p3.x) * t3
        )
        let z = 0.5 * (
            (2.0 * p1.z) +
            (-p0.z + p2.z) * t +
            (2.0 * p0.z - 5.0 * p1.z + 4.0 * p2.z - p3.z) * t2 +
            (-p0.z + 3.0 * p1.z - 3.0 * p2.z + p3.z) * t3
        )
        return HarborMeterPoint(x: x, z: z)
    }

    private static func clampToHarborBasin(_ pt: HarborMeterPoint) -> HarborMeterPoint {
        HarborMeterPoint(
            x: max(-255.0, min(255.0, pt.x)),
            z: max(-255.0, min(255.0, pt.z))
        )
    }

    private static func repelFromIslands(
        _ pt: HarborMeterPoint,
        islands: [IslandLandmass],
        clearanceMeters: Double
    ) -> HarborMeterPoint {
        var result = pt
        for island in islands {
            let safeR = island.radiusMeters + clearanceMeters
            let dist = result.distance(to: island.center)
            if dist < safeR {
                if dist > 0.01 {
                    let ux = (result.x - island.center.x) / dist
                    let uz = (result.z - island.center.z) / dist
                    result = HarborMeterPoint(
                        x: island.center.x + ux * safeR,
                        z: island.center.z + uz * safeR
                    )
                } else {
                    result = HarborMeterPoint(x: island.center.x + safeR, z: island.center.z)
                }
            }
        }
        return clampToHarborBasin(result)
    }
}
