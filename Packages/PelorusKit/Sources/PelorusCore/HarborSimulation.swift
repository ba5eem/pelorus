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
    public var wakeWaypoints: [HarborMeterPoint]
    public var yieldSlowdownRemainingSeconds: Double
    public var isGhostSignal: Bool
    public var hasCorruptedChecksum: Bool
    public var omitHeading511: Bool
    public var isConcealedInFog: Bool
    public var fogRevealRemainingSeconds: Double
    public var ghostDissolveProgress: Double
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
        wakeWaypoints: [HarborMeterPoint] = [],
        yieldSlowdownRemainingSeconds: Double = 0,
        isGhostSignal: Bool = false,
        hasCorruptedChecksum: Bool = false,
        omitHeading511: Bool = false,
        isConcealedInFog: Bool = false,
        fogRevealRemainingSeconds: Double = 0,
        ghostDissolveProgress: Double = 0,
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
        self.wakeWaypoints = wakeWaypoints
        self.yieldSlowdownRemainingSeconds = yieldSlowdownRemainingSeconds
        self.isGhostSignal = isGhostSignal
        self.hasCorruptedChecksum = hasCorruptedChecksum
        self.omitHeading511 = omitHeading511
        self.isConcealedInFog = isConcealedInFog
        self.fogRevealRemainingSeconds = fogRevealRemainingSeconds
        self.ghostDissolveProgress = ghostDissolveProgress
        self.discoveredByPlayer = discoveredByPlayer
        self.distressCountdownSeconds = distressCountdownSeconds
        self.latestNmeaSentence = latestNmeaSentence
    }

    public var isVisiblyRevealed: Bool {
        !isConcealedInFog || fogRevealRemainingSeconds > 0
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
    case mooringSnap
    case yieldDoubleBlast(fundamentalHz: Double)
    case towlineLatch
    case ghostDissolveChime
    case fenderSoftBounce
    case rewindTick
}

public enum SessionOutcome: Equatable, Sendable {
    case active
    case victory(stars: Int, summary: String)
    case tryAgain(reason: String)
}

/// Unified, 100% deterministic maritime simulation engine powering *Pelorus: Signal & Wake*:
/// direct wake-spline conducting, tugboat towlines, Brass Pelorus fog sighting (`!AIVDM` vs. multipath ghosts),
/// Peaceful Tide harbor bell, 5-second pocket-watch rewind, and offline Daily Tides.
public final class HarborSimulationEngine {
    /// Cognitive science iMOT active trajectory limit (`PMC3911935`): cap active traffic at <= 8 vessels.
    public static let maxHumanTrackableTrafficVessels: Int = 8

    public private(set) var harbor: HarborEnvironment
    public private(set) var mode: GameMode
    public var weather: WeatherCondition
    public var timeOfDay: TimeOfDay
    public var projectionMode: GeospatialMath.ProjectionMode = .modernENU
    public var enforceThreeMileFilter: Bool = false
    public var ituShardScannerEnabled: Bool = true

    /// Anytime Peaceful Tide Harbor Bell: zero fail states, rubber-fender bounces, unhurried discovery.
    public var peacefulTideEnabled: Bool = false
    /// Accessibility Calm Tide (0.65× simulation tempo) & Fast-Forward (2.0× tempo when wakes queued).
    public var calmTideEnabled: Bool = false
    public var fastForwardEnabled: Bool = false

    public private(set) var vessels: [SimVesselEntity] = []
    public private(set) var wildlife: [MarineAnimalEntity] = []
    public private(set) var towlines: [TugTowlineState] = []
    public private(set) var activeWarnings: [CPAResult] = []
    public private(set) var upcomingForecast: HorizonForecastPip?
    public private(set) var pelorus = PelorusSightingState(bearingDegrees: 0, halfSectorDegrees: 21.0)
    public private(set) var playerCutterId: UUID?

    public private(set) var elapsedSeconds: Double = 0
    public private(set) var score: Int = 0
    public private(set) var completedObjectives: Int = 0
    public private(set) var targetObjectives: Int = 6
    public private(set) var safetyIncidents: Int = 0
    public private(set) var usedRewind: Bool = false
    public private(set) var statusBanner: String = ""
    public private(set) var outcome: SessionOutcome = .active
    public private(set) var activeMission: StoryMission?
    public private(set) var isEndlessSandbox: Bool = false

    public private(set) var newlyDiscoveredVesselIds: Set<String> = []
    public private(set) var newlyDiscoveredWildlife: Set<WildlifeSpecies> = []
    public private(set) var pendingAudioEvents: [SimulationAudioEvent] = []

    private var rng: DeterministicRNG
    private var rewindBuffer = RewindRingBuffer(maxSnapshots: 14)
    private var spawnCooldown: Double = 5.5
    private var maxConcurrentVessels: Int = 6
    private var allowEmergencies: Bool = false
    private var allowGhostContacts: Bool = false

    private static let vesselGivenNames = [
        "MALAMA", "KAIMANA", "HOKU", "MAHI", "KOA", "MOANA", "NALU",
        "AURORA", "POLARSTERN", "NORDKAPP", "MAAS", "SENTOSA", "LAPU",
        "ORION", "PELAGIC", "TRADEWIND", "PACIFICA", "HALCYON", "SOLSTICE"
    ]

    // MARK: - Cold-Launch Ki Toy Cove (<3s to first touch, <30s to first docking!)

    public static func makeFirstLaunchCove(peacefulDefault: Bool = false) -> HarborSimulationEngine {
        let firstWakeMission = MissionCatalog.mission(forId: "first-wake")
        let engine = HarborSimulationEngine(mission: firstWakeMission)
        engine.peacefulTideEnabled = peacefulDefault
        return engine
    }

    public init(mission: StoryMission) {
        let env = HarborWorldCatalog.harbor(forId: mission.harborId)
        self.harbor = env
        self.mode = mission.mode
        self.weather = mission.weather
        self.timeOfDay = mission.timeOfDay
        self.activeMission = mission
        self.targetObjectives = mission.targetGoalCount
        self.isEndlessSandbox = false
        self.peacefulTideEnabled = (mission.mode == .explorer)

        var seedHash: UInt64 = 0xCBF29CE484222325
        for b in mission.id.utf8 {
            seedHash ^= UInt64(b)
            seedHash &*= 0x100000001B3
        }
        self.rng = DeterministicRNG(seed: seedHash)
        setupInitialWorld(for: mission)
        rewindBuffer.recordIfDue(captureSnapshot())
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
        self.peacefulTideEnabled = (sandbox.mode == .explorer && !sandbox.randomEmergencies)
        self.rng = DeterministicRNG(seed: sandbox.seed)
        self.maxConcurrentVessels = max(2, min(Self.maxHumanTrackableTrafficVessels, sandbox.vesselCount))
        self.allowEmergencies = sandbox.randomEmergencies || sandbox.mode == .coastGuard
        self.allowGhostContacts = sandbox.ghostRadarContacts || sandbox.mode == .commandCenter || sandbox.weather == .fog
        setupSandboxWorld(includeWildlife: sandbox.includeMarineWildlife)
        rewindBuffer.recordIfDue(captureSnapshot())
    }

    public init(restoringSnapshot snap: SimulationSnapshot) {
        self.harbor = HarborWorldCatalog.harbor(forId: snap.harborId)
        self.activeMission = snap.missionId.map { MissionCatalog.mission(forId: $0) }
        self.mode = snap.mode
        self.weather = snap.weather
        self.timeOfDay = snap.timeOfDay
        self.isEndlessSandbox = snap.isEndlessSandbox
        self.peacefulTideEnabled = snap.peacefulTideEnabled
        self.calmTideEnabled = snap.calmTideEnabled
        self.elapsedSeconds = snap.elapsedSeconds
        self.score = snap.score
        self.completedObjectives = snap.completedObjectives
        self.targetObjectives = snap.targetObjectives
        self.safetyIncidents = snap.safetyIncidents
        self.usedRewind = snap.usedRewind
        self.statusBanner = snap.statusBanner
        self.playerCutterId = snap.playerCutterId
        self.vessels = snap.vessels
        self.wildlife = snap.wildlife
        self.towlines = snap.towlines
        self.upcomingForecast = snap.upcomingForecast
        self.pelorus = snap.pelorus
        self.rng = DeterministicRNG(restoringState: snap.rngState)
        self.spawnCooldown = snap.spawnCooldown
        self.maxConcurrentVessels = min(Self.maxHumanTrackableTrafficVessels, snap.maxConcurrentVessels)
        self.allowEmergencies = snap.allowEmergencies
        self.allowGhostContacts = snap.allowGhostContacts
        rewindBuffer.recordIfDue(snap)
    }

    public static func makeDailyChallenge(for date: Date = Date()) -> HarborSimulationEngine {
        let seed = DeterministicRNG.dailySeed(for: date)
        var tempRng = DeterministicRNG(seed: seed)
        let harborIds = ["honolulu", "cebu", "rotterdam", "norway", "singapore"]
        let pickedHarbor = tempRng.pick(from: harborIds) ?? "honolulu"
        let pickedWeather = tempRng.pick(from: [WeatherCondition.clear, .fog, .storm]) ?? .clear
        let pickedTime = tempRng.pick(from: TimeOfDay.allCases) ?? .sunset

        let config = SandboxConfiguration(
            title: "Daily Tide · \(DeterministicRNG.dailyDateCode(for: date))",
            harborId: pickedHarbor,
            mode: .harborMaster,
            vesselCount: 7,
            weather: pickedWeather,
            timeOfDay: pickedTime,
            includeMarineWildlife: true,
            randomEmergencies: true,
            ghostRadarContacts: pickedWeather == .fog,
            seed: seed
        )
        let engine = HarborSimulationEngine(sandbox: config)
        engine.isEndlessSandbox = false
        engine.peacefulTideEnabled = false
        engine.targetObjectives = 7
        engine.statusBanner = "Daily Tide · \(DeterministicRNG.dailyDateCode(for: date))"
        return engine
    }

    public var canRewind: Bool {
        rewindBuffer.canRewind
    }

    public func drainAudioEvents() -> [SimulationAudioEvent] {
        let copy = pendingAudioEvents
        pendingAudioEvents.removeAll()
        return copy
    }

    // MARK: - Snapshot & 5-Second Pocket-Watch Rewind

    public func captureSnapshot() -> SimulationSnapshot {
        SimulationSnapshot(
            harborId: harbor.id,
            missionId: activeMission?.id,
            mode: mode,
            weather: weather,
            timeOfDay: timeOfDay,
            isEndlessSandbox: isEndlessSandbox,
            peacefulTideEnabled: peacefulTideEnabled,
            calmTideEnabled: calmTideEnabled,
            elapsedSeconds: elapsedSeconds,
            score: score,
            completedObjectives: completedObjectives,
            targetObjectives: targetObjectives,
            safetyIncidents: safetyIncidents,
            usedRewind: usedRewind,
            statusBanner: statusBanner,
            playerCutterId: playerCutterId,
            vessels: vessels,
            wildlife: wildlife,
            towlines: towlines,
            upcomingForecast: upcomingForecast,
            pelorus: pelorus,
            rngState: rng.state,
            spawnCooldown: spawnCooldown,
            maxConcurrentVessels: maxConcurrentVessels,
            allowEmergencies: allowEmergencies,
            allowGhostContacts: allowGhostContacts
        )
    }

    /// Rewinds the entire harbor 5 seconds back in time! Eliminates *Flight Control* rage-quits while
    /// keeping Star 3 reserved for unassisted Master Mariner runs.
    @discardableResult
    public func rewindFiveSeconds() -> Bool {
        guard let target = rewindBuffer.popRewindTarget(currentElapsedSeconds: elapsedSeconds, rewindWindowSeconds: 5.0) else {
            return false
        }
        self.elapsedSeconds = target.elapsedSeconds
        self.score = target.score
        self.completedObjectives = target.completedObjectives
        self.safetyIncidents = target.safetyIncidents
        self.usedRewind = true
        self.outcome = .active
        self.playerCutterId = target.playerCutterId
        self.vessels = target.vessels
        self.wildlife = target.wildlife
        self.towlines = target.towlines
        self.upcomingForecast = target.upcomingForecast
        self.pelorus = target.pelorus
        self.rng = DeterministicRNG(restoringState: target.rngState)
        self.spawnCooldown = target.spawnCooldown
        self.statusBanner = "Pocket-watch rewound 5s — paint a clear wake!"
        updateCollisionPredictions(motionScale: 3.2)
        pendingAudioEvents.append(.rewindTick)
        return true
    }

    // MARK: - World Initialization

    private func setupInitialWorld(for mission: StoryMission) {
        allowEmergencies = (mission.mode == .coastGuard || mission.specialMechanic == .perfectStormRescue)
        allowGhostContacts = (mission.mode == .commandCenter || mission.specialMechanic == .ghostShipInvestigation || mission.weather == .fog)
        let rawCap = mission.difficulty == .advanced ? 8 : (mission.difficulty == .intermediate ? 6 : 4)
        maxConcurrentVessels = min(Self.maxHumanTrackableTrafficVessels, rawCap)
        statusBanner = mission.storyHook

        // Always station a responsive Coast Guard / Harbor Tug at the service slipway in unified Signal & Wake!
        spawnPlayerCoastGuardCutter()

        // Wordless Kishōtenketsu Act I (Ki): One friendly Coral Ferry gliding into easy thumb reach toward Pier ●!
        if mission.specialMechanic == .kishotenketsuFirstWake {
            spawnAmbientWildlife(count: 3)
            let ferrySpec = VesselCatalog.spec(forId: "island-ferry")
            let passengerDock = harbor.docks.first(where: { $0.category == .passenger }) ?? harbor.docks[0]
            let startPt = HarborMeterPoint(x: passengerDock.position.x * 0.45, z: 92.0)
            let hdg = GeospatialMath.bearingDegrees(from: startPt, to: passengerDock.position)
            var starterFerry = makeVesselEntity(
                spec: ferrySpec,
                position: startPt,
                heading: hdg,
                speedKnots: 6.8,
                state: .inbound
            )
            starterFerry.requiredDockCategory == passengerDock.category ? () : ()
            vessels.append(starterFerry)
            spawnCooldown = 9.0
            prepareNextHorizonForecast()
            return
        }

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

        if mission.specialMechanic == .giantContainerArrival {
            let giantSpec = VesselCatalog.spec(forId: "ultra-container-giant")
            let gate = harbor.spawnGates.first ?? HarborMeterPoint(x: 0, z: 235)
            let giant = makeVesselEntity(spec: giantSpec, position: gate, heading: 185, speedKnots: 8.8)
            vessels.append(giant)
            pendingAudioEvents.append(.shipHorn(fundamentalHz: giantSpec.hornFundamentalHz))
        }

        let initialCount = mission.mode == .explorer ? 3 : 2
        for _ in 0..<initialCount {
            spawnNextTrafficVessel(fromForecast: nil)
        }
        prepareNextHorizonForecast()
    }

    private func setupSandboxWorld(includeWildlife: Bool) {
        statusBanner = harbor.name
        spawnPlayerCoastGuardCutter()
        if includeWildlife {
            spawnAmbientWildlife(count: 4)
        }
        let starterShips = min(maxConcurrentVessels, peacefulTideEnabled ? 3 : 4)
        for _ in 0..<starterShips {
            spawnNextTrafficVessel(fromForecast: nil)
        }
        prepareNextHorizonForecast()
    }

    private func spawnPlayerCoastGuardCutter() {
        guard playerCutterId == nil else { return }
        let cutterSpec = VesselCatalog.spec(forId: "harbor-tug")
        let rescueDock = harbor.docks.first(where: { $0.category == .service }) ?? harbor.docks[0]
        let startPos = HarborMeterPoint(x: rescueDock.position.x, z: rescueDock.position.z + 24)
        let cutter = makeVesselEntity(
            spec: cutterSpec,
            position: startPos,
            heading: 0,
            speedKnots: 0,
            state: .holdingOrbit
        )
        playerCutterId = cutter.id
        vessels.append(cutter)
    }

    private func spawnAmbientWildlife(count: Int) {
        let pool: [WildlifeSpecies] = harbor.id == "antarctica"
            ? [.humpbackMother, .emperorPenguins, .baskingShark]
            : [.spinnerDolphins, .humpbackMother, .greenSeaTurtle, .baskingShark]

        for i in 0..<count {
            let sp = pool[i % pool.count]
            let px = rng.nextDouble(in: -135...135)
            let pz = rng.nextDouble(in: -20...155)
            let hdg = rng.nextDouble(in: 0...359)
            wildlife.append(
                MarineAnimalEntity(
                    species: sp,
                    position: HarborMeterPoint(x: px, z: pz),
                    headingDegrees: hdg,
                    speedKnots: sp == .spinnerDolphins ? 6.2 : 2.8
                )
            )
        }
    }

    // MARK: - Fair Bearing-Clearance Traffic Spawning & 8-Second Horizon Forecast

    private var activeTrafficCount: Int {
        vessels.filter { $0.id != playerCutterId && $0.specId != "sunken-treasure-galleon" }.count
    }

    private var effectiveTrafficCap: Int {
        if peacefulTideEnabled {
            return min(4, maxConcurrentVessels)
        }
        return min(Self.maxHumanTrackableTrafficVessels, maxConcurrentVessels)
    }

    private func selectClearSpawnGate() -> HarborMeterPoint {
        let candidates = harbor.spawnGates.isEmpty ? [HarborMeterPoint(x: 0, z: 235)] : harbor.spawnGates
        // Pick a gate with at least 48m clearance from any existing vessel to eliminate unfair overlapping spawns!
        let shuffledOffset = rng.nextInt(in: 0...(max(0, candidates.count - 1)))
        for k in 0..<candidates.count {
            let base = candidates[(k + shuffledOffset) % candidates.count]
            let jittered = HarborMeterPoint(
                x: max(-240, min(240, base.x + rng.nextDouble(in: -18...18))),
                z: max(-240, min(245, base.z + rng.nextDouble(in: -12...12)))
            )
            let tooClose = vessels.contains { $0.position.distance(to: jittered) < 48.0 }
            if !tooClose {
                return jittered
            }
        }
        return candidates[0]
    }

    private func prepareNextHorizonForecast() {
        let spawnGhost = !peacefulTideEnabled && allowGhostContacts && rng.nextBool(probability: 0.32)
        let spec: VesselSpec
        if spawnGhost {
            spec = VesselCatalog.spec(forId: "phantom-fog-schooner")
        } else {
            let eligible = VesselCatalog.all.filter {
                $0.rarity != .mystery && $0.archetype != .shipwreck
            }
            spec = rng.pick(from: eligible) ?? VesselCatalog.all[0]
        }

        let matchingCategories = Set(harbor.docks.map(\.category))
        let dockCat = matchingCategories.contains(spec.preferredDock)
            ? spec.preferredDock
            : (harbor.docks.first?.category ?? .cargo)

        let entry = selectClearSpawnGate()
        let brg = GeospatialMath.bearingDegrees(from: HarborMeterPoint(x: 0, z: 0), to: entry)
        let willDisable = !peacefulTideEnabled && !spawnGhost && allowEmergencies && rng.nextBool(probability: 0.36)
        let isFoggy = (weather == .fog || spawnGhost)

        upcomingForecast = HorizonForecastPip(
            specId: spec.id,
            dockCategory: dockCat,
            entryPoint: entry,
            bearingFromCenterDegrees: brg,
            secondsUntilArrival: spawnCooldown,
            isFogMystery: isFoggy,
            willNeedRescue: willDisable
        )
    }

    private func spawnNextTrafficVessel(fromForecast forecast: HorizonForecastPip?) {
        guard activeTrafficCount < effectiveTrafficCap else { return }

        let spawnGhost: Bool
        let spec: VesselSpec
        let gate: HarborMeterPoint
        let startDisabled: Bool

        if let fc = forecast {
            spec = VesselCatalog.spec(forId: fc.specId)
            spawnGhost = (spec.id == "phantom-fog-schooner")
            gate = vessels.contains(where: { $0.position.distance(to: fc.entryPoint) < 42.0 })
                ? selectClearSpawnGate()
                : fc.entryPoint
            startDisabled = fc.willNeedRescue
        } else {
            spawnGhost = !peacefulTideEnabled && allowGhostContacts && rng.nextBool(probability: 0.30)
            if spawnGhost {
                spec = VesselCatalog.spec(forId: "phantom-fog-schooner")
            } else {
                let eligible = VesselCatalog.all.filter { $0.rarity != .mystery && $0.archetype != .shipwreck }
                spec = rng.pick(from: eligible) ?? VesselCatalog.all[0]
            }
            gate = selectClearSpawnGate()
            startDisabled = !peacefulTideEnabled && !spawnGhost && allowEmergencies && rng.nextBool(probability: 0.35)
        }

        let targetCenter = HarborMeterPoint(x: rng.nextDouble(in: -55...55), z: -65)
        let hdg = GeospatialMath.bearingDegrees(from: gate, to: targetCenter)
        let handling = VesselHandlingProfile.profile(for: spec)
        let speed = startDisabled ? 2.1 : handling.cruiseSpeedKnots

        var entity = makeVesselEntity(
            spec: spec,
            position: gate,
            heading: hdg,
            speedKnots: speed,
            state: spawnGhost ? .ghostContact : (startDisabled ? .disabledDrifting : .inbound)
        )

        // In fog or ghost missions, outer contacts arrive shrouded in mist until swept by the Brass Pelorus beam!
        if weather == .fog || spawnGhost {
            entity.isConcealedInFog = true
            entity.fogRevealRemainingSeconds = 0
        }

        if spawnGhost {
            entity.isGhostSignal = true
            entity.hasCorruptedChecksum = true
            entity.omitHeading511 = true
            entity.latestNmeaSentence = buildAivdmSentence(for: entity)
        } else if startDisabled {
            entity.distressCountdownSeconds = 58.0
            statusBanner = "SOS: \(entity.vesselCallsign) drifting — drag Tugboat (✚) towline!"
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

    // MARK: - Unified Player Touch Verbs (Signal & Wake)

    /// Single Tap on any vessel: always sounds its authentic horn & stamps it into the Illustrated Logbook!
    @discardableResult
    public func inspectOrDiscoverVessel(id: UUID) -> SimVesselEntity? {
        guard let idx = vessels.firstIndex(where: { $0.id == id }) else { return nil }
        let spec = VesselCatalog.spec(forId: vessels[idx].specId)

        if !vessels[idx].discoveredByPlayer && !vessels[idx].isGhostSignal {
            vessels[idx].discoveredByPlayer = true
            newlyDiscoveredVesselIds.insert(spec.id)
            score += 35
            if mode == .explorer {
                completedObjectives += 1
                pendingAudioEvents.append(.discoveryChime)
                evaluateVictoryIfReady()
            }
        }

        pendingAudioEvents.append(.shipHorn(fundamentalHz: spec.hornFundamentalHz))
        statusBanner = "\(spec.name) (\(vessels[idx].requiredDockCategory.emblemGlyph))"
        return vessels[idx]
    }

    /// Single Tap on marine wildlife: triggers playful breach/song and stamps the Field Logbook!
    @discardableResult
    public func discoverWildlife(id: UUID) -> MarineAnimalEntity? {
        guard let idx = wildlife.firstIndex(where: { $0.id == id }) else { return nil }
        if !wildlife[idx].discoveredByPlayer {
            wildlife[idx].discoveredByPlayer = true
            newlyDiscoveredWildlife.insert(wildlife[idx].species)
            score += 45
            pendingAudioEvents.append(.discoveryChime)
            if mode == .explorer {
                completedObjectives += 1
                evaluateVictoryIfReady()
            }
        }
        pendingAudioEvents.append(.whaleSong)
        statusBanner = "\(wildlife[idx].species.rawValue) spotted!"
        return wildlife[idx]
    }

    /// Double-Tap Yield Horn: blasts two short COLREGs whistles (`··`) and slows vessel to half-ahead for 4.5s!
    public func triggerYieldHorn(vesselId: UUID) {
        guard let idx = vessels.firstIndex(where: { $0.id == vesselId }),
              vessels[idx].state != .disabledDrifting,
              vessels[idx].specId != "sunken-treasure-galleon" else { return }
        let spec = VesselCatalog.spec(forId: vessels[idx].specId)
        vessels[idx].yieldSlowdownRemainingSeconds = 4.5
        pendingAudioEvents.append(.yieldDoubleBlast(fundamentalHz: spec.hornFundamentalHz))
        statusBanner = "\(vessels[idx].vesselCallsign) sounded half-ahead yield (··)"
    }

    /// Direct Capacitive Wake-Spline Painting: fits a smooth Catmull-Rom seafoam wake ribbon across the water!
    public func assignWakePath(
        vesselId: UUID,
        rawPoints: [HarborMeterPoint],
        targetDockId: String? = nil
    ) {
        guard let vIdx = vessels.firstIndex(where: { $0.id == vesselId }) else { return }
        // Ghost ships cannot be routed; disabled ships must be towed by a tug!
        guard !vessels[vIdx].isGhostSignal else { return }
        if vessels[vIdx].state == .disabledDrifting {
            statusBanner = "Engine out! Drag a yellow towline from the Tugboat (✚)!"
            return
        }

        let resolvedDock = targetDockId.flatMap { id in harbor.docks.first(where: { $0.id == id }) }
        let spline = WakeSplineEngine.buildWakeWaypoints(
            start: vessels[vIdx].position,
            rawInputPoints: rawPoints,
            destinationOverride: resolvedDock?.position,
            islands: harbor.islands
        )
        guard !spline.isEmpty else { return }

        vessels[vIdx].wakeWaypoints = spline
        vessels[vIdx].customWaypoint = spline.first
        vessels[vIdx].assignedDockId = resolvedDock?.id
        vessels[vIdx].state = .routedToDock

        let spec = VesselCatalog.spec(forId: vessels[vIdx].specId)
        let handling = VesselHandlingProfile.profile(for: spec)
        if vessels[vIdx].id == playerCutterId {
            vessels[vIdx].speedKnots = 18.0
        } else if vessels[vIdx].speedKnots < handling.cruiseSpeedKnots {
            vessels[vIdx].speedKnots = handling.cruiseSpeedKnots
        }

        if let dock = resolvedDock {
            pendingAudioEvents.append(.tugDoubleToot)
            if vessels[vIdx].id == playerCutterId {
                statusBanner = "Tug towing inbound to \(dock.name)!"
            } else if dock.category == vessels[vIdx].requiredDockCategory {
                statusBanner = "\(vessels[vIdx].vesselCallsign) following wake to \(dock.category.emblemGlyph) \(dock.name)."
            } else {
                statusBanner = "Tip: \(vessels[vIdx].vesselCallsign) matches \(vessels[vIdx].requiredDockCategory.emblemGlyph) piers!"
            }
        }
    }

    /// Two-Tap Switch Control / Assistive Routing: Tap Ship -> Tap Pier plots an automatic island-avoiding spline!
    public func assignVessel(_ vesselId: UUID, toDock dockId: String) {
        guard let vIdx = vessels.firstIndex(where: { $0.id == vesselId }),
              let dock = harbor.docks.first(where: { $0.id == dockId }) else { return }

        let autoSpline = WakeSplineEngine.buildAutoAssistSpline(
            from: vessels[vIdx].position,
            to: dock.position,
            islands: harbor.islands
        )
        vessels[vIdx].wakeWaypoints = autoSpline
        vessels[vIdx].customWaypoint = autoSpline.first ?? dock.position
        vessels[vIdx].assignedDockId = (vessels[vIdx].id == playerCutterId && towlines.isEmpty) ? nil : dock.id
        vessels[vIdx].state = .routedToDock

        let spec = VesselCatalog.spec(forId: vessels[vIdx].specId)
        let handling = VesselHandlingProfile.profile(for: spec)
        vessels[vIdx].speedKnots = vessels[vIdx].id == playerCutterId ? 18.0 : max(vessels[vIdx].speedKnots, handling.cruiseSpeedKnots)
        pendingAudioEvents.append(.tugDoubleToot)
    }

    /// Sets an open-water waypoint for a vessel, player tug, or the baby whale calf in Finding Mama.
    public func sendEntityToWaterPoint(vesselId: UUID?, animalId: UUID?, point: HarborMeterPoint) {
        if let aId = animalId, let aIdx = wildlife.firstIndex(where: { $0.id == aId }) {
            let hdg = GeospatialMath.bearingDegrees(from: wildlife[aIdx].position, to: point)
            wildlife[aIdx].headingDegrees = hdg
            wildlife[aIdx].speedKnots = 7.5
            statusBanner = "Guiding \(wildlife[aIdx].species.rawValue)..."
            return
        }

        let targetVesselId = vesselId ?? playerCutterId
        guard let vId = targetVesselId,
              let vIdx = vessels.firstIndex(where: { $0.id == vId }) else { return }
        assignWakePath(vesselId: vessels[vIdx].id, rawPoints: [point], targetDockId: nil)
    }

    /// Physical Tugboat Towline Slinging: drag from Tugboat (`✚`) onto a distressed or heavy vessel!
    public func dispatchTowline(fromTugId explicitTugId: UUID? = nil, toTargetVesselId targetId: UUID) {
        if playerCutterId == nil {
            spawnPlayerCoastGuardCutter()
        }
        guard let tugId = explicitTugId ?? playerCutterId,
              tugId != targetId,
              let tIdx = vessels.firstIndex(where: { $0.id == tugId }),
              let target = vessels.first(where: { $0.id == targetId }),
              !target.isGhostSignal else { return }

        towlines.removeAll(where: { $0.tugVesselId == tugId || $0.distressedVesselId == targetId })
        let alreadyClose = vessels[tIdx].position.distance(to: target.position) <= 30.0
        towlines.append(
            TugTowlineState(
                tugVesselId: tugId,
                distressedVesselId: targetId,
                isLatched: alreadyClose
            )
        )

        let autoIntercept = WakeSplineEngine.buildAutoAssistSpline(
            from: vessels[tIdx].position,
            to: target.position,
            islands: harbor.islands
        )
        vessels[tIdx].wakeWaypoints = autoIntercept
        vessels[tIdx].customWaypoint = autoIntercept.first ?? target.position
        vessels[tIdx].speedKnots = 21.0
        vessels[tIdx].state = .routedToDock

        pendingAudioEvents.append(alreadyClose ? .towlineLatch : .tugDoubleToot)
        statusBanner = alreadyClose
            ? "Towline latched onto \(target.vesselCallsign)! Draw wake to Rescue Pier (✚)!"
            : "Tugboat racing to cast towline onto \(target.vesselCallsign)!"
    }

    public func dispatchRescue(toDistressedVesselId targetId: UUID) {
        dispatchTowline(fromTugId: playerCutterId, toTargetVesselId: targetId)
    }

    /// Diegetic Brass Pelorus Sighting Ring: rotating the brass bezel sweeps a golden radar/AIS beam across fog!
    public func setPelorusBearing(_ degrees: Double, activelySweeping: Bool = true) {
        pelorus.bearingDegrees = PelorusBeamResolver.normalizeDegrees(degrees)
        pelorus.isActivelySweeping = activelySweeping
        evaluatePelorusBeamContacts(dt: 0.16)
    }

    /// Legacy / Direct Command Verdict API (also triggered automatically by holding the Brass Pelorus beam on a contact).
    public func submitCommandVerdict(vesselId: UUID, markAsReal: Bool) {
        guard let idx = vessels.firstIndex(where: { $0.id == vesselId }) else { return }
        let vessel = vessels[idx]
        let decoded = AisCodec.decodeSentence(vessel.latestNmeaSentence)
        let actuallyReal = !vessel.isGhostSignal && (decoded?.validChecksum == true)

        if markAsReal == actuallyReal {
            score += 125
            completedObjectives += 1
            pendingAudioEvents.append(actuallyReal ? .discoveryChime : .ghostDissolveChime)
            statusBanner = actuallyReal
                ? "AIS Verified: \(vessel.vesselCallsign) (*\(decoded?.expectedChecksum ?? "OK"))!"
                : "Multipath Ghost Unmasked (\(vessel.mmsi)) — false echo dissolved!"
            if !actuallyReal || mode == .commandCenter {
                vessels.remove(at: idx)
            } else {
                vessels[idx].isConcealedInFog = false
                vessels[idx].fogRevealRemainingSeconds = 30.0
            }
            evaluateVictoryIfReady()
        } else {
            if !peacefulTideEnabled {
                safetyIncidents += 1
            }
            pendingAudioEvents.append(.radioSquelchError)
        }
    }

    // MARK: - Deterministic Simulation Step

    public func step(deltaTime dt: Double) {
        guard outcome == .active, dt > 0 else { return }
        let tempoMultiplier = calmTideEnabled ? 0.65 : (fastForwardEnabled ? 1.85 : 1.0)
        let clampedDt = min(dt, 0.2) * tempoMultiplier
        elapsedSeconds += clampedDt

        let motionScale = 3.2

        // 1. Resolve Brass Pelorus Sighting Beam against fog-shrouded `!AIVDM` ships & multipath ghosts
        evaluatePelorusBeamContacts(dt: clampedDt)

        // 2. Update Marine Wildlife
        updateWildlife(dt: clampedDt, motionScale: motionScale)

        // 3. Update Towlines & Coupled Tug Rescue Mechanics
        updateTowlines(dt: clampedDt)

        var indicesToRemove: Set<Int> = []

        for i in vessels.indices {
            if vessels[i].specId == "sunken-treasure-galleon" { continue }

            // Decay fog reveal window gently when outside Pelorus beam in dense fog
            if vessels[i].fogRevealRemainingSeconds > 0 {
                vessels[i].fogRevealRemainingSeconds = max(0, vessels[i].fogRevealRemainingSeconds - clampedDt)
            }
            if vessels[i].yieldSlowdownRemainingSeconds > 0 {
                vessels[i].yieldSlowdownRemainingSeconds = max(0, vessels[i].yieldSlowdownRemainingSeconds - clampedDt)
            }

            // Skip autonomous steering if this vessel is currently latched behind a towing tug!
            if let activeTow = towlines.first(where: { $0.distressedVesselId == vessels[i].id && $0.isLatched }),
               let tug = vessels.first(where: { $0.id == activeTow.tugVesselId }) {
                followTowingTug(vesselIndex: i, tug: tug, hawserLength: activeTow.hawserLengthMeters, dt: clampedDt)
                if checkTowedRescueCompletion(vesselIndex: i) {
                    indicesToRemove.insert(i)
                }
                continue
            }

            let spec = VesselCatalog.spec(forId: vessels[i].specId)
            let handling = VesselHandlingProfile.profile(for: spec)
            let hasTugAssist = towlines.contains(where: { $0.distressedVesselId == vessels[i].id })

            // Advance along multi-point Wake Spline
            if !vessels[i].wakeWaypoints.isEmpty {
                vessels[i].customWaypoint = vessels[i].wakeWaypoints.first
            }

            if let wp = vessels[i].customWaypoint {
                let distToWp = vessels[i].position.distance(to: wp)
                let arrivalRadius = vessels[i].wakeWaypoints.count <= 1 ? 17.5 : 13.5

                if distToWp < arrivalRadius {
                    if !vessels[i].wakeWaypoints.isEmpty {
                        vessels[i].wakeWaypoints.removeFirst()
                    }
                    if let nextWp = vessels[i].wakeWaypoints.first {
                        vessels[i].customWaypoint = nextWp
                    } else {
                        vessels[i].customWaypoint = nil
                        // Reached end of wake spline — check if docked!
                        if let dockId = vessels[i].assignedDockId,
                           let dock = harbor.docks.first(where: { $0.id == dockId }),
                           vessels[i].id != playerCutterId {
                            let matchedCategory = (dock.category == vessels[i].requiredDockCategory)
                            score += matchedCategory ? 160 : 80
                            completedObjectives += 1
                            newlyDiscoveredVesselIds.insert(spec.id)
                            pendingAudioEvents.append(.mooringSnap)
                            statusBanner = "\(vessels[i].vesselCallsign) moored at \(dock.category.emblemGlyph) \(dock.name)!"
                            indicesToRemove.insert(i)
                            evaluateVictoryIfReady()
                            continue
                        } else if vessels[i].id == playerCutterId {
                            // If tug reached a rescue dock while towing a vessel, complete the tow rescue!
                            vessels[i].speedKnots = 0
                        }
                    }
                } else {
                    let desiredBearing = GeospatialMath.bearingDegrees(from: vessels[i].position, to: wp)
                    let effectiveTurnRate = handling.maxTurnRateDegPerSec * (hasTugAssist ? 1.85 : 1.0)
                    vessels[i].headingDegrees = smoothTurn(
                        current: vessels[i].headingDegrees,
                        target: desiredBearing,
                        maxTurnRateDegPerSec: effectiveTurnRate,
                        dt: clampedDt
                    )
                }
            }

            // Distressed vessel storm drift countdown
            if vessels[i].state == .disabledDrifting, var timer = vessels[i].distressCountdownSeconds {
                timer -= clampedDt
                vessels[i].distressCountdownSeconds = timer
                if timer <= 0 {
                    vessels[i].distressCountdownSeconds = 48.0
                    if !peacefulTideEnabled && !isEndlessSandbox {
                        safetyIncidents += 1
                        pendingAudioEvents.append(.collisionWarningPing)
                        statusBanner = "\(vessels[i].vesselCallsign) scraped the shoal! Tap Rewind (5s) or tow with Tug (✚)!"
                    }
                }
            }

            // Compute speed with Double-Tap Half-Ahead Yield support
            let yieldFactor = vessels[i].yieldSlowdownRemainingSeconds > 0 ? handling.yieldHalfAheadFactor : 1.0
            let effectiveSpeed = vessels[i].speedKnots * yieldFactor

            let vel = GeospatialMath.velocityMetersPerSecond(
                headingDegrees: vessels[i].headingDegrees,
                speedKnots: effectiveSpeed,
                worldScale: motionScale
            )
            var nextPos = HarborMeterPoint(
                x: vessels[i].position.x + vel.vx * clampedDt,
                z: vessels[i].position.z + vel.vz * clampedDt
            )

            // Gentle island surf repulsion
            for island in harbor.islands {
                let dist = nextPos.distance(to: island.center)
                let safeR = island.radiusMeters + 11.5
                if dist < safeR && dist > 0.1 {
                    let pushX = (nextPos.x - island.center.x) / dist
                    let pushZ = (nextPos.z - island.center.z) / dist
                    nextPos = HarborMeterPoint(
                        x: island.center.x + pushX * safeR,
                        z: island.center.z + pushZ * safeR
                    )
                    vessels[i].headingDegrees = PelorusBeamResolver.normalizeDegrees(vessels[i].headingDegrees + 52.0)
                }
            }

            if abs(nextPos.x) > 260 || abs(nextPos.z) > 268 {
                let backToCenter = GeospatialMath.bearingDegrees(from: nextPos, to: HarborMeterPoint(x: 0, z: -35))
                vessels[i].headingDegrees = backToCenter
                nextPos.x = max(-256, min(256, nextPos.x))
                nextPos.z = max(-264, min(264, nextPos.z))
            }

            vessels[i].position = nextPos

            if Int(elapsedSeconds * 5) % 10 == 0 {
                vessels[i].latestNmeaSentence = buildAivdmSentence(for: vessels[i])
            }
        }

        if !indicesToRemove.isEmpty {
            let removedIds = Set(indicesToRemove.map { vessels[$0].id })
            towlines.removeAll { removedIds.contains($0.distressedVesselId) || removedIds.contains($0.tugVesselId) }
            for idx in indicesToRemove.sorted(by: >) {
                vessels.remove(at: idx)
            }
        }

        // 4. Recompute CPA collision predictions & Peaceful Tide soft fender bounces
        updateCollisionPredictions(motionScale: motionScale)

        // 5. Update 8-Second Horizon Arrival Forecast & Spawn Next Vessel cleanly
        spawnCooldown -= clampedDt
        if var fc = upcomingForecast {
            fc.secondsUntilArrival = max(0, spawnCooldown)
            upcomingForecast = fc
        }
        if spawnCooldown <= 0 {
            let dueForecast = upcomingForecast
            spawnNextTrafficVessel(fromForecast: dueForecast)
            spawnCooldown = peacefulTideEnabled ? 9.5 : (mode == .harborMaster ? 7.0 : 8.2)
            prepareNextHorizonForecast()
        }

        // 6. Record deterministic 1-second snapshot for 5-Second Pocket-Watch Rewind
        rewindBuffer.recordIfDue(captureSnapshot())
    }

    // MARK: - Subsystem Updaters

    private func evaluatePelorusBeamContacts(dt: Double) {
        let beamOrigin = HarborMeterPoint(x: 0, z: -135)
        var lockedCallsign: String?
        var lockedMMSI: String?
        var lockedIsGhost = false
        var ghostsPurged: [Int] = []

        for i in vessels.indices where vessels[i].id != playerCutterId {
            guard PelorusBeamResolver.isPointIlluminated(vessels[i].position, from: beamOrigin, pelorus: pelorus) else {
                continue
            }

            let decoded = AisCodec.decodeSentence(vessels[i].latestNmeaSentence)
            let validAis = !vessels[i].isGhostSignal && (decoded?.validChecksum == true)

            if lockedCallsign == nil {
                lockedCallsign = vessels[i].vesselCallsign
                lockedMMSI = vessels[i].mmsi
                lockedIsGhost = !validAis
            }

            if validAis {
                let wasHidden = vessels[i].isConcealedInFog && vessels[i].fogRevealRemainingSeconds <= 0
                vessels[i].fogRevealRemainingSeconds = 15.0
                if wasHidden {
                    score += 45
                    pendingAudioEvents.append(.discoveryChime)
                    statusBanner = "Pelorus Sighted: \(vessels[i].vesselCallsign) (\(vessels[i].requiredDockCategory.emblemGlyph)) — draw wake!"
                    if mode == .commandCenter && activeMission?.specialMechanic != .ghostShipInvestigation {
                        completedObjectives += 1
                        evaluateVictoryIfReady()
                    }
                }
            } else {
                // Multipath Radar Ghost (*FF invalid checksum) shimmers and dissolves inside the Pelorus beam!
                vessels[i].ghostDissolveProgress += dt * 1.9
                if vessels[i].ghostDissolveProgress >= 1.0 {
                    ghostsPurged.append(i)
                }
            }
        }

        pelorus.lockedVesselCallsign = lockedCallsign
        pelorus.lockedMMSI = lockedMMSI
        pelorus.lockedSignalIsGhost = lockedIsGhost

        for idx in ghostsPurged.sorted(by: >) {
            let ghostMMSI = vessels[idx].mmsi
            vessels.remove(at: idx)
            score += 130
            completedObjectives += 1
            pendingAudioEvents.append(.ghostDissolveChime)
            statusBanner = "Multipath radar ghost (\(ghostMMSI)) dissolved by Pelorus beam!"
            evaluateVictoryIfReady()
        }
    }

    private func updateTowlines(dt: Double) {
        for tIdx in towlines.indices {
            guard let tugIdx = vessels.firstIndex(where: { $0.id == towlines[tIdx].tugVesselId }),
                  let targetIdx = vessels.firstIndex(where: { $0.id == towlines[tIdx].distressedVesselId }) else {
                continue
            }

            let dist = vessels[tugIdx].position.distance(to: vessels[targetIdx].position)
            if !towlines[tIdx].isLatched {
                // Keep tug steering toward drifting target until hawser latches!
                if vessels[tugIdx].assignedDockId == nil {
                    vessels[tugIdx].customWaypoint = vessels[targetIdx].position
                }
                if dist <= 28.0 {
                    towlines[tIdx].isLatched = true
                    vessels[targetIdx].distressCountdownSeconds = nil
                    pendingAudioEvents.append(.towlineLatch)
                    // Auto-plot a clean initial wake toward the nearest Rescue Pier (✚), which player can redraw freely!
                    if let rescueDock = harbor.docks.first(where: { $0.category == .service }) ?? harbor.docks.first {
                        let towSpline = WakeSplineEngine.buildAutoAssistSpline(
                            from: vessels[tugIdx].position,
                            to: rescueDock.position,
                            islands: harbor.islands
                        )
                        vessels[tugIdx].wakeWaypoints = towSpline
                        vessels[tugIdx].customWaypoint = towSpline.first ?? rescueDock.position
                        vessels[tugIdx].assignedDockId = rescueDock.id
                        vessels[tugIdx].speedKnots = 13.5
                    }
                    statusBanner = "Hawser latched! Towing \(vessels[targetIdx].vesselCallsign) to Rescue Slip (✚)!"
                }
            }
        }
    }

    private func followTowingTug(vesselIndex: Int, tug: SimVesselEntity, hawserLength: Double, dt: Double) {
        let dist = vessels[vesselIndex].position.distance(to: tug.position)
        let pullBearing = GeospatialMath.bearingDegrees(from: vessels[vesselIndex].position, to: tug.position)
        vessels[vesselIndex].headingDegrees = smoothTurn(
            current: vessels[vesselIndex].headingDegrees,
            target: pullBearing,
            maxTurnRateDegPerSec: 80.0,
            dt: dt
        )
        if dist > hawserLength {
            let rad = pullBearing * .pi / 180.0
            let targetX = tug.position.x - sin(rad) * hawserLength
            let targetZ = tug.position.z + (-cos(rad)) * hawserLength
            vessels[vesselIndex].position = HarborMeterPoint(
                x: vessels[vesselIndex].position.x + (targetX - vessels[vesselIndex].position.x) * min(1.0, dt * 6.0),
                z: vessels[vesselIndex].position.z + (targetZ - vessels[vesselIndex].position.z) * min(1.0, dt * 6.0)
            )
        }
        vessels[vesselIndex].speedKnots = tug.speedKnots
    }

    private func checkTowedRescueCompletion(vesselIndex: Int) -> Bool {
        let pos = vessels[vesselIndex].position
        guard let rescueDock = harbor.docks.first(where: {
            ($0.category == .service || $0.category == vessels[vesselIndex].requiredDockCategory) &&
            $0.position.distance(to: pos) <= 28.0
        }) else {
            return false
        }
        let spec = VesselCatalog.spec(forId: vessels[vesselIndex].specId)
        score += 200
        completedObjectives += 1
        newlyDiscoveredVesselIds.insert(spec.id)
        pendingAudioEvents.append(.rescueBell)
        statusBanner = "Rescued \(vessels[vesselIndex].vesselCallsign) safely at \(rescueDock.name)!"
        if let cId = playerCutterId, let cIdx = vessels.firstIndex(where: { $0.id == cId }) {
            vessels[cIdx].speedKnots = 0
            vessels[cIdx].wakeWaypoints.removeAll()
            vessels[cIdx].customWaypoint = nil
            vessels[cIdx].assignedDockId = nil
        }
        evaluateVictoryIfReady()
        return true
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
            guard vessels[i].id != playerCutterId,
                  !vessels[i].isGhostSignal,
                  vessels[i].speedKnots > 1.0 else { continue }
            let velA = GeospatialMath.velocityMetersPerSecond(
                headingDegrees: vessels[i].headingDegrees,
                speedKnots: vessels[i].speedKnots,
                worldScale: motionScale
            )
            for j in (i + 1)..<vessels.count {
                guard vessels[j].id != playerCutterId,
                      !vessels[j].isGhostSignal,
                      vessels[j].speedKnots > 1.0 else { continue }
                let velB = GeospatialMath.velocityMetersPerSecond(
                    headingDegrees: vessels[j].headingDegrees,
                    speedKnots: vessels[j].speedKnots,
                    worldScale: motionScale
                )

                let currentDist = vessels[i].position.distance(to: vessels[j].position)
                if currentDist < 13.5 {
                    // Gently separate hulls with elastic fender physics
                    vessels[i].headingDegrees = PelorusBeamResolver.normalizeDegrees(vessels[i].headingDegrees + 75)
                    vessels[j].headingDegrees = PelorusBeamResolver.normalizeDegrees(vessels[j].headingDegrees + 285)
                    vessels[i].wakeWaypoints.removeAll()
                    vessels[j].wakeWaypoints.removeAll()

                    if peacefulTideEnabled {
                        pendingAudioEvents.append(.fenderSoftBounce)
                        statusBanner = "Friendly fender bump! Draw a fresh wake when ready."
                    } else if !isEndlessSandbox {
                        safetyIncidents += 1
                        pendingAudioEvents.append(.collisionWarningPing)
                        statusBanner = "Fender bump! Double-tap ships to yield (··) or tap Rewind (5s)!"
                    }
                } else if let cpa = GeospatialMath.computeCPA(
                    idA: vessels[i].id,
                    posA: vessels[i].position,
                    velA: velA,
                    idB: vessels[j].id,
                    posB: vessels[j].position,
                    velB: velB,
                    horizonSeconds: 18.0
                ), cpa.distanceAtCPAMeters < 26.0 {
                    warnings.append(cpa)
                }
            }
        }
        activeWarnings = warnings
    }

    private func evaluateVictoryIfReady() {
        guard !isEndlessSandbox, completedObjectives >= targetObjectives else { return }
        let stars: Int
        if safetyIncidents == 0 && !usedRewind {
            stars = 3
        } else if safetyIncidents <= 1 {
            stars = 2
        } else {
            stars = 1
        }
        let title = activeMission?.title ?? "Daily Tide"
        let badge = stars == 3 ? "Master Mariner — Flawless Seamanship" : (stars == 2 ? "Shipshape Watch" : "Safe Harbor")
        outcome = .victory(
            stars: stars,
            summary: "\(title) · \(badge) (\(score) pts)"
        )
    }

    private func smoothTurn(current: Double, target: Double, maxTurnRateDegPerSec: Double, dt: Double) -> Double {
        var diff = ((target - current + 540.0).truncatingRemainder(dividingBy: 360.0)) - 180.0
        if diff < -180.0 { diff += 360.0 }
        let maxStep = maxTurnRateDegPerSec * dt
        let clamped = max(-maxStep, min(maxStep, diff))
        return PelorusBeamResolver.normalizeDegrees(current + clamped)
    }
}
