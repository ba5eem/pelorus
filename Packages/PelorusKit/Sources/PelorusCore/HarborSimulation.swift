import Foundation

public enum VesselOperationalState: String, Codable, Equatable, Sendable {
    case inbound
    case routedToDock
    case holdingOrbit
    case dockingComplete
    case disabledDrifting
    case beingRescued
    case ghostContact
    case clearedByCommand
}

public struct SimVesselEntity: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let specId: String
    public let vesselCallsign: String
    public let mmsi: String
    public let requiredDockCategory: DockCategory
    public var position: HarborMeterPoint
    public var headingDegrees: Double
    public var speedKnots: Double
    public var state: VesselOperationalState
    public var assignedDockId: String?
    public var customWaypoint: HarborMeterPoint?
    public var isGhostSignal: Bool
    public var hasCorruptedChecksum: Bool
    public var omitHeading511: Bool
    public var discoveredByPlayer: Bool
    public var distressCountdownSeconds: Double?
    public var latestNmeaSentence: String

    public init(
        id: UUID = UUID(),
        specId: String,
        vesselCallsign: String,
        mmsi: String,
        requiredDockCategory: DockCategory,
        position: HarborMeterPoint,
        headingDegrees: Double,
        speedKnots: Double,
        state: VesselOperationalState = .inbound,
        assignedDockId: String? = nil,
        customWaypoint: HarborMeterPoint? = nil,
        isGhostSignal: Bool = false,
        hasCorruptedChecksum: Bool = false,
        omitHeading511: Bool = false,
        discoveredByPlayer: Bool = false,
        distressCountdownSeconds: Double? = nil,
        latestNmeaSentence: String = ""
    ) {
        self.id = id
        self.specId = specId
        self.vesselCallsign = vesselCallsign
        self.mmsi = mmsi
        self.requiredDockCategory = requiredDockCategory
        self.position = position
        self.headingDegrees = headingDegrees
        self.speedKnots = speedKnots
        self.state = state
        self.assignedDockId = assignedDockId
        self.customWaypoint = customWaypoint
        self.isGhostSignal = isGhostSignal
        self.hasCorruptedChecksum = hasCorruptedChecksum
        self.omitHeading511 = omitHeading511
        self.discoveredByPlayer = discoveredByPlayer
        self.distressCountdownSeconds = distressCountdownSeconds
        self.latestNmeaSentence = latestNmeaSentence
    }
}

public enum SimulationAudioEvent: Equatable, Sendable {
    case shipHorn(fundamentalHz: Double)
    case tugDoubleToot
    case discoveryChime
    case rescueBell
    case collisionWarningPing
    case whaleSong
    case radioSquelchError
}

public enum SessionOutcome: Equatable, Sendable {
    case active
    case victory(stars: Int, summary: String)
    case tryAgain(reason: String)
}

/// Unified, 100% deterministic maritime simulation engine powering Explorer, Coast Guard,
/// Harbor Master, Command Center, Endless Sandbox, and Offline Daily Challenges.
public final class HarborSimulationEngine {
    public private(set) var harbor: HarborEnvironment
    public private(set) var mode: GameMode
    public var weather: WeatherCondition
    public var timeOfDay: TimeOfDay
    public var projectionMode: GeospatialMath.ProjectionMode = .modernENU
    public var enforceThreeMileFilter: Bool = false
    public var ituShardScannerEnabled: Bool = true

    public private(set) var vessels: [SimVesselEntity] = []
    public private(set) var wildlife: [MarineAnimalEntity] = []
    public private(set) var activeWarnings: [CPAResult] = []
    public private(set) var playerCutterId: UUID?

    public private(set) var elapsedSeconds: Double = 0
    public private(set) var score: Int = 0
    public private(set) var completedObjectives: Int = 0
    public private(set) var targetObjectives: Int = 6
    public private(set) var safetyIncidents: Int = 0
    public private(set) var statusBanner: String = "The harbor is calm and ready."
    public private(set) var outcome: SessionOutcome = .active
    public private(set) var activeMission: StoryMission?
    public private(set) var isEndlessSandbox: Bool = false

    public private(set) var newlyDiscoveredVesselIds: Set<String> = []
    public private(set) var newlyDiscoveredWildlife: Set<WildlifeSpecies> = []
    public private(set) var pendingAudioEvents: [SimulationAudioEvent] = []

    private var rng: DeterministicRNG
    private var spawnCooldown: Double = 4.0
    private var maxConcurrentVessels: Int = 7
    private var allowEmergencies: Bool = false
    private var allowGhostContacts: Bool = false

    private static let vesselGivenNames = [
        "MALAMA", "KAIMANA", "HOKU", "MAHI", "KOA", "MOANA", "NALU",
        "AURORA", "POLARSTERN", "NORDKAPP", "MAAS", "SENTOSA", "LAPU",
        "ORION", "PELAGIC", "TRADEWIND", "PACIFICA", "HALCYON", "SOLSTICE"
    ]

    public init(mission: StoryMission) {
        let env = HarborWorldCatalog.harbor(forId: mission.harborId)
        self.harbor = env
        self.mode = mission.mode
        self.weather = mission.weather
        self.timeOfDay = mission.timeOfDay
        self.activeMission = mission
        self.targetObjectives = mission.targetGoalCount
        self.isEndlessSandbox = false

        var seedHash: UInt64 = 0xCBF29CE484222325
        for b in mission.id.utf8 {
            seedHash ^= UInt64(b)
            seedHash &*= 0x100000001B3
        }
        self.rng = DeterministicRNG(seed: seedHash)
        setupInitialWorld(for: mission)
    }

    public init(sandbox: SandboxConfiguration) {
        let env = HarborWorldCatalog.harbor(forId: sandbox.harborId)
        self.harbor = env
        self.mode = sandbox.mode
        self.weather = sandbox.weather
        self.timeOfDay = sandbox.timeOfDay
        self.activeMission = nil
        self.isEndlessSandbox = true
        self.targetObjectives = 999
        self.rng = DeterministicRNG(seed: sandbox.seed)
        self.maxConcurrentVessels = max(3, min(24, sandbox.vesselCount))
        self.allowEmergencies = sandbox.randomEmergencies || sandbox.mode == .coastGuard
        self.allowGhostContacts = sandbox.ghostRadarContacts || sandbox.mode == .commandCenter
        setupSandboxWorld(includeWildlife: sandbox.includeMarineWildlife)
    }

    public static func makeDailyChallenge(for date: Date = Date()) -> HarborSimulationEngine {
        let seed = DeterministicRNG.dailySeed(for: date)
        var tempRng = DeterministicRNG(seed: seed)
        let harborIds = ["honolulu", "cebu", "rotterdam", "norway"]
        let pickedHarbor = tempRng.pick(from: harborIds) ?? "honolulu"
        let pickedWeather = tempRng.pick(from: [WeatherCondition.clear, .fog, .storm]) ?? .clear
        let pickedTime = tempRng.pick(from: TimeOfDay.allCases) ?? .sunset

        let config = SandboxConfiguration(
            title: "Daily Watch · \(DeterministicRNG.dailyDateCode(for: date))",
            harborId: pickedHarbor,
            mode: .harborMaster,
            vesselCount: 9,
            weather: pickedWeather,
            timeOfDay: pickedTime,
            includeMarineWildlife: true,
            randomEmergencies: true,
            ghostRadarContacts: false,
            seed: seed
        )
        let engine = HarborSimulationEngine(sandbox: config)
        engine.isEndlessSandbox = false
        engine.targetObjectives = 8
        engine.statusBanner = "Offline Daily Challenge (\(DeterministicRNG.dailyDateCode(for: date))) — Berth 8 ships cleanly!"
        return engine
    }

    public func drainAudioEvents() -> [SimulationAudioEvent] {
        let copy = pendingAudioEvents
        pendingAudioEvents.removeAll()
        return copy
    }

    // MARK: - World Initialization

    private func setupInitialWorld(for mission: StoryMission) {
        allowEmergencies = (mission.mode == .coastGuard || mission.specialMechanic == .perfectStormRescue)
        allowGhostContacts = (mission.mode == .commandCenter || mission.specialMechanic == .ghostShipInvestigation)
        maxConcurrentVessels = mission.difficulty == .advanced ? 9 : (mission.difficulty == .intermediate ? 7 : 5)
        statusBanner = mission.storyHook

        // Spawn wildlife appropriate to harbor & mission
        if mission.specialMechanic == .findingMamaWhale {
            let mama = MarineAnimalEntity(
                species: .humpbackMother,
                position: HarborMeterPoint(x: -115, z: 35),
                headingDegrees: 90,
                speedKnots: 1.5
            )
            let calf = MarineAnimalEntity(
                species: .humpbackCalf,
                position: HarborMeterPoint(x: 95, z: 125),
                headingDegrees: 285,
                speedKnots: 4.5
            )
            wildlife.append(contentsOf: [mama, calf])
            statusBanner = "Tap the Baby Whale Calf, then tap near Mama Whale to guide it safely home!"
        } else {
            spawnAmbientWildlife(count: 4)
        }

        if mission.specialMechanic == .lostTreasureHunt {
            let galleonSpec = VesselCatalog.spec(forId: "sunken-treasure-galleon")
            let wreck = makeVesselEntity(
                spec: galleonSpec,
                position: harbor.shipwreckSpot,
                heading: 42,
                speedKnots: 0,
                state: .holdingOrbit
            )
            vessels.append(wreck)
        }

        if mission.mode == .coastGuard {
            spawnPlayerCoastGuardCutter()
        }

        if mission.specialMechanic == .giantContainerArrival {
            let giantSpec = VesselCatalog.spec(forId: "ultra-container-giant")
            let gate = harbor.spawnGates.first ?? HarborMeterPoint(x: 0, z: 245)
            let giant = makeVesselEntity(spec: giantSpec, position: gate, heading: 355, speedKnots: 10.5)
            vessels.append(giant)
            pendingAudioEvents.append(.shipHorn(fundamentalHz: giantSpec.hornFundamentalHz))
        }

        let initialCount = mission.mode == .explorer ? 5 : 3
        for _ in 0..<initialCount {
            spawnNextTrafficVessel()
        }
    }

    private func setupSandboxWorld(includeWildlife: Bool) {
        statusBanner = "Sandbox active in \(harbor.name) — tap any vessel or wildlife to interact!"
        if includeWildlife {
            spawnAmbientWildlife(count: 5)
        }
        if mode == .coastGuard {
            spawnPlayerCoastGuardCutter()
        }
        let starterShips = min(maxConcurrentVessels, 6)
        for _ in 0..<starterShips {
            spawnNextTrafficVessel()
        }
    }

    private func spawnPlayerCoastGuardCutter() {
        let cutterSpec = VesselCatalog.spec(forId: "coast-guard-cutter")
        let rescueDock = harbor.docks.first(where: { $0.category == .service }) ?? harbor.docks[0]
        let startPos = HarborMeterPoint(x: rescueDock.position.x, z: rescueDock.position.z + 28)
        let cutter = makeVesselEntity(
            spec: cutterSpec,
            position: startPos,
            heading: 180,
            speedKnots: 0,
            state: .holdingOrbit
        )
        playerCutterId = cutter.id
        vessels.append(cutter)
    }

    private func spawnAmbientWildlife(count: Int) {
        let pool: [WildlifeSpecies] = harbor.id == "antarctica"
            ? [.humpbackMother, .emperorPenguins, .baskingShark]
            : [.humpbackMother, .spinnerDolphins, .greenSeaTurtle, .baskingShark]

        for i in 0..<count {
            let sp = pool[i % pool.count]
            let px = rng.nextDouble(in: -135...135)
            let pz = rng.nextDouble(in: -25...165)
            let hdg = rng.nextDouble(in: 0...359)
            wildlife.append(
                MarineAnimalEntity(
                    species: sp,
                    position: HarborMeterPoint(x: px, z: pz),
                    headingDegrees: hdg,
                    speedKnots: sp == .spinnerDolphins ? 6.5 : 3.0
                )
            )
        }
    }

    private func spawnNextTrafficVessel() {
        guard vessels.count < maxConcurrentVessels + (playerCutterId != nil ? 1 : 0) else { return }

        let spawnGhost = allowGhostContacts && rng.nextBool(probability: 0.34)
        let spec: VesselSpec
        if spawnGhost {
            spec = VesselCatalog.spec(forId: "phantom-fog-schooner")
        } else {
            let eligible = VesselCatalog.all.filter { $0.rarity != .mystery }
            spec = rng.pick(from: eligible) ?? VesselCatalog.all[0]
        }

        let baseGate = rng.pick(from: harbor.spawnGates) ?? HarborMeterPoint(x: 0, z: 240)
        let jitteredGate = HarborMeterPoint(
            x: baseGate.x + rng.nextDouble(in: -24...24),
            z: baseGate.z + rng.nextDouble(in: -16...16)
        )
        let targetCenter = HarborMeterPoint(x: rng.nextDouble(in: -60...60), z: -70)
        let hdg = GeospatialMath.bearingDegrees(from: jitteredGate, to: targetCenter)

        let startDisabled = !spawnGhost && allowEmergencies && rng.nextBool(probability: 0.38)
        let speed = startDisabled ? 1.8 : min(15.0, max(7.5, spec.maxSpeedKnots * 0.55))

        var entity = makeVesselEntity(
            spec: spec,
            position: jitteredGate,
            heading: hdg,
            speedKnots: speed,
            state: spawnGhost ? .ghostContact : (startDisabled ? .disabledDrifting : .inbound)
        )

        if spawnGhost {
            entity.isGhostSignal = true
            entity.hasCorruptedChecksum = true
            entity.omitHeading511 = true
            entity.latestNmeaSentence = buildAivdmSentence(for: entity)
        } else if startDisabled {
            entity.distressCountdownSeconds = 65.0
            statusBanner = "MAYDAY: \(entity.vesselCallsign) lost power! Tap to dispatch rescue!"
        }

        vessels.append(entity)
    }

    private func makeVesselEntity(
        spec: VesselSpec,
        position: HarborMeterPoint,
        heading: Double,
        speedKnots: Double,
        state: VesselOperationalState = .inbound
    ) -> SimVesselEntity {
        let given = rng.pick(from: Self.vesselGivenNames) ?? "PELORUS"
        let suffix = rng.nextInt(in: 101_000...998_999)
        let mid = spec.sampleMidPrefix.count == 3 ? spec.sampleMidPrefix : "367"
        let mmsi = "\(mid)\(String(format: "%06d", suffix))"

        let matchingCategories = Set(harbor.docks.map(\.category))
        let dockCat = matchingCategories.contains(spec.preferredDock)
            ? spec.preferredDock
            : (harbor.docks.first?.category ?? .cargo)

        var entity = SimVesselEntity(
            specId: spec.id,
            vesselCallsign: "MV \(given)",
            mmsi: mmsi,
            requiredDockCategory: dockCat,
            position: position,
            headingDegrees: heading,
            speedKnots: speedKnots,
            state: state
        )
        entity.latestNmeaSentence = buildAivdmSentence(for: entity)
        return entity
    }

    private func buildAivdmSentence(for vessel: SimVesselEntity) -> String {
        let coord = GeospatialMath.meterPointToCoordinate(point: vessel.position, origin: harbor.originCoordinate)
        return AisCodec.encodeType1Sentence(
            mmsi: vessel.mmsi,
            coordinate: coord,
            sogKnots: vessel.speedKnots,
            cogDegrees: vessel.headingDegrees,
            trueHeading: vessel.omitHeading511 ? nil : Int(vessel.headingDegrees.rounded()),
            navStatusCode: vessel.state == .disabledDrifting ? 2 : 0,
            channel: vessel.mmsi.last.map { Int(String($0))?.isMultiple(of: 2) == true ? "A" : "B" } ?? "A",
            corruptChecksum: vessel.hasCorruptedChecksum
        )
    }

    // MARK: - Player Actions Across All 4 Modes

    /// Tapping a vessel discovers it (Explorer / Encyclopedia) and sounds a friendly horn in Explorer mode.
    public func inspectOrDiscoverVessel(id: UUID) -> SimVesselEntity? {
        guard let idx = vessels.firstIndex(where: { $0.id == id }) else { return nil }
        let spec = VesselCatalog.spec(forId: vessels[idx].specId)

        if !vessels[idx].discoveredByPlayer {
            vessels[idx].discoveredByPlayer = true
            newlyDiscoveredVesselIds.insert(spec.id)
            score += 35
            if mode == .explorer {
                completedObjectives += 1
                pendingAudioEvents.append(.discoveryChime)
                statusBanner = "Discovered \(spec.name)! \(spec.kidSummary)"
                evaluateVictoryIfReady()
            }
        }

        if mode == .explorer {
            pendingAudioEvents.append(.shipHorn(fundamentalHz: spec.hornFundamentalHz))
        }
        return vessels[idx]
    }

    public func discoverWildlife(id: UUID) -> MarineAnimalEntity? {
        guard let idx = wildlife.firstIndex(where: { $0.id == id }) else { return nil }
        if !wildlife[idx].discoveredByPlayer {
            wildlife[idx].discoveredByPlayer = true
            newlyDiscoveredWildlife.insert(wildlife[idx].species)
            score += 40
            if mode == .explorer {
                completedObjectives += 1
                evaluateVictoryIfReady()
            }
        }
        pendingAudioEvents.append(.whaleSong)
        statusBanner = "\(wildlife[idx].species.rawValue): \(wildlife[idx].species.funFact)"
        return wildlife[idx]
    }

    /// Harbor Master: Assigns a vessel to a chosen dock.
    public func assignVessel(_ vesselId: UUID, toDock dockId: String) {
        guard let vIdx = vessels.firstIndex(where: { $0.id == vesselId }),
              let dock = harbor.docks.first(where: { $0.id == dockId }) else { return }

        guard vessels[vIdx].id != playerCutterId else {
            vessels[vIdx].customWaypoint = dock.position
            return
        }

        vessels[vIdx].assignedDockId = dock.id
        vessels[vIdx].customWaypoint = dock.position
        vessels[vIdx].state = .routedToDock
        if vessels[vIdx].speedKnots < 6.0 {
            vessels[vIdx].speedKnots = 10.0
        }

        if dock.category == vessels[vIdx].requiredDockCategory {
            statusBanner = "\(vessels[vIdx].vesselCallsign) cleared inbound to \(dock.name)."
            pendingAudioEvents.append(.tugDoubleToot)
        } else {
            statusBanner = "Note: \(vessels[vIdx].vesselCallsign) prefers a \(vessels[vIdx].requiredDockCategory.rawValue)!"
        }
    }

    /// Sets an open-water waypoint for a vessel, player cutter, or the baby whale calf in Finding Mama.
    public func sendEntityToWaterPoint(vesselId: UUID?, animalId: UUID?, point: HarborMeterPoint) {
        if let aId = animalId, let aIdx = wildlife.firstIndex(where: { $0.id == aId }) {
            let hdg = GeospatialMath.bearingDegrees(from: wildlife[aIdx].position, to: point)
            wildlife[aIdx].headingDegrees = hdg
            wildlife[aIdx].speedKnots = 7.5
            statusBanner = "Guiding \(wildlife[aIdx].species.rawValue) across the channel..."
            return
        }

        let targetVesselId = vesselId ?? playerCutterId
        guard let vId = targetVesselId,
              let vIdx = vessels.firstIndex(where: { $0.id == vId }) else { return }

        vessels[vIdx].customWaypoint = point
        vessels[vIdx].assignedDockId = nil
        if vessels[vIdx].id == playerCutterId {
            vessels[vIdx].speedKnots = 24.0
            vessels[vIdx].state = .routedToDock
            statusBanner = "Coast Guard Cutter underway to rescue coordinates!"
        } else if vessels[vIdx].state != .disabledDrifting {
            vessels[vIdx].state = .routedToDock
            if vessels[vIdx].speedKnots < 5.0 { vessels[vIdx].speedKnots = 9.0 }
            statusBanner = "\(vessels[vIdx].vesselCallsign) steering to new waypoint."
        }
    }

    /// Coast Guard: Dispatches the player's cutter directly to a distressed vessel.
    public func dispatchRescue(toDistressedVesselId targetId: UUID) {
        guard let target = vessels.first(where: { $0.id == targetId }) else { return }
        if playerCutterId == nil {
            spawnPlayerCoastGuardCutter()
        }
        guard let cutterId = playerCutterId,
              let cIdx = vessels.firstIndex(where: { $0.id == cutterId }) else { return }

        vessels[cIdx].customWaypoint = target.position
        vessels[cIdx].speedKnots = 26.0
        vessels[cIdx].state = .routedToDock
        pendingAudioEvents.append(.tugDoubleToot)
        statusBanner = "Cutter racing to assist \(target.vesselCallsign)!"
    }

    /// Command Center: Player verifies a valid `!AIVDM` transmission or flags a corrupted ghost contact.
    public func submitCommandVerdict(vesselId: UUID, markAsReal: Bool) {
        guard let idx = vessels.firstIndex(where: { $0.id == vesselId }) else { return }
        let vessel = vessels[idx]
        let actuallyReal = !vessel.isGhostSignal && !vessel.hasCorruptedChecksum

        if markAsReal == actuallyReal {
            score += 125
            completedObjectives += 1
            pendingAudioEvents.append(.discoveryChime)
            statusBanner = actuallyReal
                ? "Verified \(vessel.vesselCallsign) (*\(AisCodec.decodeSentence(vessel.latestNmeaSentence)?.expectedChecksum ?? "OK")) — cleared into channel!"
                : "Unmasked false ghost contact (\(vessel.mmsi)) — multipath artifact purged!"
            vessels.remove(at: idx)
            evaluateVictoryIfReady()
        } else {
            safetyIncidents += 1
            score = max(0, score - 50)
            pendingAudioEvents.append(.radioSquelchError)
            statusBanner = actuallyReal
                ? "Careful! \(vessel.vesselCallsign) had a valid NMEA checksum!"
                : "Warning! \(vessel.vesselCallsign) had a corrupted *FF checksum (Ghost Contact)!"
        }
    }

    // MARK: - Deterministic Simulation Step

    public func step(deltaTime dt: Double) {
        guard outcome == .active, dt > 0 else { return }
        let clampedDt = min(dt, 0.2)
        elapsedSeconds += clampedDt

        // World motion scale so ships cross a 450m miniature harbor smoothly in ~35–55 seconds
        let motionScale = 3.2

        // 1. Update Wildlife & Finding Mama reunion check
        updateWildlife(dt: clampedDt, motionScale: motionScale)

        // 2. Keep player cutter tracking any distressed ship if nearby
        let cutterPosition = playerCutterId.flatMap { id in vessels.first(where: { $0.id == id })?.position }

        var indicesToRemove: [Int] = []

        for i in vessels.indices {
            // Static shipwreck stays put
            if vessels[i].specId == "sunken-treasure-galleon" { continue }

            // Steer toward waypoint / dock if assigned
            if let wp = vessels[i].customWaypoint {
                let distToWp = vessels[i].position.distance(to: wp)
                if distToWp < 18.0 {
                    if let dockId = vessels[i].assignedDockId,
                       let dock = harbor.docks.first(where: { $0.id == dockId }) {
                        // Successfully berthed!
                        let matchedCategory = (dock.category == vessels[i].requiredDockCategory)
                        let spec = VesselCatalog.spec(forId: vessels[i].specId)
                        score += matchedCategory ? 150 : 75
                        completedObjectives += 1
                        newlyDiscoveredVesselIds.insert(spec.id)
                        pendingAudioEvents.append(.shipHorn(fundamentalHz: spec.hornFundamentalHz))
                        statusBanner = "\(vessels[i].vesselCallsign) safely berthed at \(dock.name)!"
                        indicesToRemove.append(i)
                        evaluateVictoryIfReady()
                        continue
                    } else if vessels[i].id == playerCutterId {
                        vessels[i].speedKnots = 0
                        vessels[i].customWaypoint = nil
                    } else {
                        vessels[i].customWaypoint = nil
                    }
                } else {
                    let desiredBearing = GeospatialMath.bearingDegrees(from: vessels[i].position, to: wp)
                    vessels[i].headingDegrees = smoothTurn(
                        current: vessels[i].headingDegrees,
                        target: desiredBearing,
                        maxTurnRateDegPerSec: vessels[i].id == playerCutterId ? 95.0 : 42.0,
                        dt: clampedDt
                    )
                }
            }

            // Distressed vessel drift & rescue proximity check
            if vessels[i].state == .disabledDrifting {
                if let cPos = cutterPosition, cPos.distance(to: vessels[i].position) < 28.0 {
                    vessels[i].state = .beingRescued
                    vessels[i].distressCountdownSeconds = nil
                    score += 180
                    completedObjectives += 1
                    pendingAudioEvents.append(.rescueBell)
                    statusBanner = "Rescued crew aboard \(vessels[i].vesselCallsign)!"
                    indicesToRemove.append(i)
                    evaluateVictoryIfReady()
                    continue
                }

                if var timer = vessels[i].distressCountdownSeconds {
                    timer -= clampedDt
                    vessels[i].distressCountdownSeconds = timer
                    if timer <= 0 && mode != .explorer && !isEndlessSandbox {
                        safetyIncidents += 1
                        vessels[i].distressCountdownSeconds = 45.0
                        statusBanner = "\(vessels[i].vesselCallsign) grounded on shoals — emergency tow deployed!"
                    }
                }
            }

            // Advance vessel position
            let vel = GeospatialMath.velocityMetersPerSecond(
                headingDegrees: vessels[i].headingDegrees,
                speedKnots: vessels[i].speedKnots,
                worldScale: motionScale
            )
            var nextPos = HarborMeterPoint(
                x: vessels[i].position.x + vel.vx * clampedDt,
                z: vessels[i].position.z + vel.vz * clampedDt
            )

            // Gentle island avoidance / boundary wrap so ships stay inside the miniature harbor stage
            for island in harbor.islands {
                let dist = nextPos.distance(to: island.center)
                let safeR = island.radiusMeters + 12.0
                if dist < safeR && dist > 0.1 {
                    let pushX = (nextPos.x - island.center.x) / dist
                    let pushZ = (nextPos.z - island.center.z) / dist
                    nextPos = HarborMeterPoint(
                        x: island.center.x + pushX * safeR,
                        z: island.center.z + pushZ * safeR
                    )
                    vessels[i].headingDegrees = (vessels[i].headingDegrees + 55.0).truncatingRemainder(dividingBy: 360.0)
                }
            }

            if abs(nextPos.x) > 265 || abs(nextPos.z) > 275 {
                let backToCenter = GeospatialMath.bearingDegrees(from: nextPos, to: HarborMeterPoint(x: 0, z: -40))
                vessels[i].headingDegrees = backToCenter
                nextPos.x = max(-260, min(260, nextPos.x))
                nextPos.z = max(-270, min(270, nextPos.z))
            }

            vessels[i].position = nextPos

            // Refresh synthetic !AIVDM frame periodically
            if Int(elapsedSeconds * 5) % 10 == 0 {
                vessels[i].latestNmeaSentence = buildAivdmSentence(for: vessels[i])
            }
        }

        for idx in indicesToRemove.sorted(by: >) {
            vessels.remove(at: idx)
        }

        // 3. Recompute CPA collision predictions
        updateCollisionPredictions(motionScale: motionScale)

        // 4. Spawn fresh harbor traffic
        spawnCooldown -= clampedDt
        if spawnCooldown <= 0 {
            spawnNextTrafficVessel()
            spawnCooldown = mode == .harborMaster ? 6.5 : 8.5
        }
    }

    private func updateWildlife(dt: Double, motionScale: Double) {
        let mamaPos = wildlife.first(where: { $0.species == .humpbackMother })?.position

        for i in wildlife.indices {
            let vel = GeospatialMath.velocityMetersPerSecond(
                headingDegrees: wildlife[i].headingDegrees,
                speedKnots: wildlife[i].speedKnots,
                worldScale: motionScale * 0.75
            )
            var next = HarborMeterPoint(
                x: wildlife[i].position.x + vel.vx * dt,
                z: wildlife[i].position.z + vel.vz * dt
            )
            if abs(next.x) > 210 || abs(next.z) > 210 {
                wildlife[i].headingDegrees = GeospatialMath.bearingDegrees(from: next, to: HarborMeterPoint(x: 0, z: 20))
                next.x = max(-205, min(205, next.x))
                next.z = max(-205, min(205, next.z))
            }
            wildlife[i].position = next

            // Check Finding Mama reunion!
            if wildlife[i].species == .humpbackCalf,
               !wildlife[i].reunitedWithMother,
               let mPos = mamaPos,
               next.distance(to: mPos) < 32.0 {
                wildlife[i].reunitedWithMother = true
                wildlife[i].speedKnots = 1.5
                score += 250
                completedObjectives += 1
                pendingAudioEvents.append(.whaleSong)
                pendingAudioEvents.append(.discoveryChime)
                statusBanner = "Baby Calf reunited with Mama Whale!"
                evaluateVictoryIfReady()
            }
        }
    }

    private func updateCollisionPredictions(motionScale: Double) {
        var warnings: [CPAResult] = []
        guard vessels.count >= 2 else {
            activeWarnings = []
            return
        }

        for i in 0..<vessels.count {
            guard vessels[i].id != playerCutterId, vessels[i].speedKnots > 1.0 else { continue }
            let velA = GeospatialMath.velocityMetersPerSecond(
                headingDegrees: vessels[i].headingDegrees,
                speedKnots: vessels[i].speedKnots,
                worldScale: motionScale
            )
            for j in (i + 1)..<vessels.count {
                guard vessels[j].id != playerCutterId, vessels[j].speedKnots > 1.0 else { continue }
                let velB = GeospatialMath.velocityMetersPerSecond(
                    headingDegrees: vessels[j].headingDegrees,
                    speedKnots: vessels[j].speedKnots,
                    worldScale: motionScale
                )

                // Immediate proximity bump check in non-Explorer modes
                let currentDist = vessels[i].position.distance(to: vessels[j].position)
                if currentDist < 14.0 && mode == .harborMaster && !isEndlessSandbox {
                    safetyIncidents += 1
                    vessels[i].headingDegrees = (vessels[i].headingDegrees + 90).truncatingRemainder(dividingBy: 360)
                    vessels[j].headingDegrees = (vessels[j].headingDegrees + 270).truncatingRemainder(dividingBy: 360)
                    pendingAudioEvents.append(.collisionWarningPing)
                    statusBanner = "Near-miss between \(vessels[i].vesselCallsign) and \(vessels[j].vesselCallsign)! Tugs intervened."
                } else if let cpa = GeospatialMath.computeCPA(
                    idA: vessels[i].id,
                    posA: vessels[i].position,
                    velA: velA,
                    idB: vessels[j].id,
                    posB: vessels[j].position,
                    velB: velB,
                    horizonSeconds: 22.0
                ), cpa.distanceAtCPAMeters < 28.0 {
                    warnings.append(cpa)
                }
            }
        }
        activeWarnings = warnings
    }

    private func evaluateVictoryIfReady() {
        guard !isEndlessSandbox, completedObjectives >= targetObjectives else { return }
        let stars = safetyIncidents == 0 ? 3 : (safetyIncidents == 1 ? 2 : 1)
        let title = activeMission?.title ?? "Harbor Watch"
        outcome = .victory(
            stars: stars,
            summary: "\(title) complete! Score \(score) · \(safetyIncidents == 0 ? "Flawless seamanship" : "\(safetyIncidents) near-miss alert(s)")."
        )
    }

    private func smoothTurn(current: Double, target: Double, maxTurnRateDegPerSec: Double, dt: Double) -> Double {
        var diff = ((target - current + 540.0).truncatingRemainder(dividingBy: 360.0)) - 180.0
        if diff < -180.0 { diff += 360.0 }
        let maxStep = maxTurnRateDegPerSec * dt
        let clamped = max(-maxStep, min(maxStep, diff))
        let next = (current + clamped).truncatingRemainder(dividingBy: 360.0)
        return next < 0 ? next + 360.0 : next
    }
}
