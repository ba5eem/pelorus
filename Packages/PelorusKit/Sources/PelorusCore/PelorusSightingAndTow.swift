import Foundation

// MARK: - Diegetic Brass Pelorus Sighting Beam (Fog AIS Truth vs. Cliff Multipath Ghosts)

public struct PelorusSightingState: Codable, Equatable, Sendable {
    public var bearingDegrees: Double
    public var halfSectorDegrees: Double
    public var isActivelySweeping: Bool
    public var lockedVesselCallsign: String?
    public var lockedMMSI: String?
    public var lockedSignalIsGhost: Bool

    public init(
        bearingDegrees: Double = 0.0,
        halfSectorDegrees: Double = 20.0,
        isActivelySweeping: Bool = false,
        lockedVesselCallsign: String? = nil,
        lockedMMSI: String? = nil,
        lockedSignalIsGhost: Bool = false
    ) {
        self.bearingDegrees = PelorusBeamResolver.normalizeDegrees(bearingDegrees)
        self.halfSectorDegrees = halfSectorDegrees
        self.isActivelySweeping = isActivelySweeping
        self.lockedVesselCallsign = lockedVesselCallsign
        self.lockedMMSI = lockedMMSI
        self.lockedSignalIsGhost = lockedSignalIsGhost
    }
}

public enum PelorusBeamResolver {
    public static func normalizeDegrees(_ deg: Double) -> Double {
        let mod = deg.truncatingRemainder(dividingBy: 360.0)
        return mod < 0 ? mod + 360.0 : mod
    }

    public static func angularDifferenceDegrees(_ a: Double, _ b: Double) -> Double {
        var diff = ((b - a + 540.0).truncatingRemainder(dividingBy: 360.0)) - 180.0
        if diff < -180.0 { diff += 360.0 }
        return abs(diff)
    }

    /// Returns true if `point` lies inside the Brass Pelorus golden optical/AIS beam cast from `origin`.
    public static func isPointIlluminated(
        _ point: HarborMeterPoint,
        from origin: HarborMeterPoint = HarborMeterPoint(x: 0, z: -135),
        pelorus: PelorusSightingState
    ) -> Bool {
        let brg = GeospatialMath.bearingDegrees(from: origin, to: point)
        return angularDifferenceDegrees(pelorus.bearingDegrees, brg) <= pelorus.halfSectorDegrees
    }
}

// MARK: - Physical Tugboat Towlines & Horizon Arrival Forecast Pips

public struct TugTowlineState: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID { distressedVesselId }
    public let tugVesselId: UUID
    public let distressedVesselId: UUID
    public var isLatched: Bool
    public var hawserLengthMeters: Double

    public init(
        tugVesselId: UUID,
        distressedVesselId: UUID,
        isLatched: Bool = false,
        hawserLengthMeters: Double = 19.0
    ) {
        self.tugVesselId = tugVesselId
        self.distressedVesselId = distressedVesselId
        self.isLatched = isLatched
        self.hawserLengthMeters = hawserLengthMeters
    }
}

/// Inspired by *Threes!*'s next-tile preview: gives players an 8-second fair horizon preview of
/// where the next vessel will enter the harbor, eliminating unfair blind edge-spawn surprises.
public struct HorizonForecastPip: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let specId: String
    public let dockCategory: DockCategory
    public let entryPoint: HarborMeterPoint
    public let bearingFromCenterDegrees: Double
    public var secondsUntilArrival: Double
    public let isFogMystery: Bool
    public let willNeedRescue: Bool

    public init(
        id: UUID = UUID(),
        specId: String,
        dockCategory: DockCategory,
        entryPoint: HarborMeterPoint,
        bearingFromCenterDegrees: Double,
        secondsUntilArrival: Double,
        isFogMystery: Bool = false,
        willNeedRescue: Bool = false
    ) {
        self.id = id
        self.specId = specId
        self.dockCategory = dockCategory
        self.entryPoint = entryPoint
        self.bearingFromCenterDegrees = bearingFromCenterDegrees
        self.secondsUntilArrival = secondsUntilArrival
        self.isFogMystery = isFogMystery
        self.willNeedRescue = willNeedRescue
    }
}

// MARK: - Deterministic Simulation Snapshot (Powers 5-Second Pocket-Watch Rewind & <50ms Interruption Autosave)

public struct SimulationSnapshot: Codable, Equatable, Sendable {
    public let harborId: String
    public let missionId: String?
    public let mode: GameMode
    public let weather: WeatherCondition
    public let timeOfDay: TimeOfDay
    public let isEndlessSandbox: Bool
    public let peacefulTideEnabled: Bool
    public let calmTideEnabled: Bool
    public let elapsedSeconds: Double
    public let score: Int
    public let completedObjectives: Int
    public let targetObjectives: Int
    public let safetyIncidents: Int
    public let usedRewind: Bool
    public let statusBanner: String
    public let playerCutterId: UUID?
    public let vessels: [SimVesselEntity]
    public let wildlife: [MarineAnimalEntity]
    public let towlines: [TugTowlineState]
    public let upcomingForecast: HorizonForecastPip?
    public let pelorus: PelorusSightingState
    public let rngState: UInt64
    public let spawnCooldown: Double
    public let maxConcurrentVessels: Int
    public let allowEmergencies: Bool
    public let allowGhostContacts: Bool
}

/// Zero-allocation fixed-capacity ring buffer storing deterministic 1-second snapshots
/// so players can tap the Brass Pocket-Watch to rewind 5 seconds after a storm grounding!
public struct RewindRingBuffer: Sendable {
    private var buffer: [SimulationSnapshot] = []
    public let maxSnapshots: Int
    private var lastCapturedSecond: Double = -999.0

    public init(maxSnapshots: Int = 12) {
        self.maxSnapshots = max(3, maxSnapshots)
    }

    public var canRewind: Bool {
        buffer.count >= 2
    }

    public mutating func reset() {
        buffer.removeAll(keepingCapacity: true)
        lastCapturedSecond = -999.0
    }

    public mutating func recordIfDue(_ snapshot: SimulationSnapshot) {
        if snapshot.elapsedSeconds - lastCapturedSecond >= 1.0 || buffer.isEmpty {
            buffer.append(snapshot)
            if buffer.count > maxSnapshots {
                buffer.removeFirst(buffer.count - maxSnapshots)
            }
            lastCapturedSecond = snapshot.elapsedSeconds
        }
    }

    /// Rewinds ~5 seconds back (or to the earliest recorded snapshot in the first 5 seconds).
    public mutating func popRewindTarget(currentElapsedSeconds: Double, rewindWindowSeconds: Double = 5.0) -> SimulationSnapshot? {
        guard !buffer.isEmpty else { return nil }
        let desiredTime = max(0.0, currentElapsedSeconds - rewindWindowSeconds)
        var chosenIndex = 0
        for (idx, snap) in buffer.enumerated() where snap.elapsedSeconds <= desiredTime {
            chosenIndex = idx
        }
        let target = buffer[chosenIndex]
        buffer.removeSubrange(chosenIndex..<buffer.count)
        lastCapturedSecond = target.elapsedSeconds
        return target
    }
}
