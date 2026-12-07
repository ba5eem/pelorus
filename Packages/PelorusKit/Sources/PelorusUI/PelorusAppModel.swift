import Foundation
import SwiftUI
import Combine
import PelorusCore

public struct WaterTouchRipple: Identifiable, Equatable, Sendable {
    public let id: UUID
    public let point: HarborMeterPoint
    public let birthTime: Double
}

@MainActor
public final class PelorusAppModel: ObservableObject {
    private let store = OfflineProfileStore()

    @Published public var appState: PersistedAppState
    /// Toy-first launch: player is ALWAYS inside a living playable harbor from <1.5s!
    @Published public var hasTouchedOceanOnce: Bool = false
    @Published public var isInterruptedResumeCushion: Bool = false
    @Published public var isPaused: Bool = false
    @Published public var perspective: ViewingPerspective = .classic {
        didSet {
            PelorusHapticsEngine.shared.isSuppressedForAR = (perspective == .tabletopAR)
        }
    }

    @Published public var selectedVesselId: UUID?
    @Published public var selectedWildlifeId: UUID?

    // Live capacitive wake-painting / tug-towline draft preview state
    @Published public private(set) var draggingSourceVesselId: UUID?
    @Published public private(set) var activeDraftWakePoints: [HarborMeterPoint] = []
    @Published public private(set) var hoveredDockIdDuringDrag: String?
    @Published public private(set) var hoveredTowTargetVesselId: UUID?
    @Published public private(set) var waterRipples: [WaterTouchRipple] = []

    // Published simulation snapshot properties for 60fps SwiftUI & SceneKit reactivity
    @Published public private(set) var vessels: [SimVesselEntity] = []
    @Published public private(set) var wildlife: [MarineAnimalEntity] = []
    @Published public private(set) var towlines: [TugTowlineState] = []
    @Published public private(set) var warnings: [CPAResult] = []
    @Published public private(set) var upcomingForecast: HorizonForecastPip?
    @Published public private(set) var pelorus: PelorusSightingState = PelorusSightingState()
    @Published public private(set) var harbor: HarborEnvironment
    @Published public private(set) var mode: GameMode = .harborMaster
    @Published public private(set) var weather: WeatherCondition = .clear
    @Published public private(set) var timeOfDay: TimeOfDay = .day
    @Published public private(set) var peacefulTideEnabled: Bool = false
    @Published public private(set) var calmTideEnabled: Bool = false
    @Published public private(set) var fastForwardEnabled: Bool = false
    @Published public private(set) var canRewind: Bool = false
    @Published public private(set) var score: Int = 0
    @Published public private(set) var completedObjectives: Int = 0
    @Published public private(set) var targetObjectives: Int = 3
    @Published public private(set) var statusBanner: String = ""
    @Published public private(set) var outcome: SessionOutcome = .active
    @Published public private(set) var isEndlessSandbox: Bool = false
    @Published public private(set) var activeMissionTitle: String = ""
    @Published public private(set) var simTickCounter: Int = 0

    public private(set) var engine: HarborSimulationEngine
    private var timer: Timer?
    private var lastPelorusDetentBucket: Int = 0

    public init() {
        let loaded = store.load()
        self.appState = loaded

        // Check for a <50ms atomic interruption autosave first; otherwise open straight into active play!
        let initialEngine: HarborSimulationEngine
        var resumedFromInterruption = false

        if let savedSnap = store.loadActiveVoyageSnapshot(), savedSnap.elapsedSeconds > 1.5 {
            initialEngine = HarborSimulationEngine(restoringSnapshot: savedSnap)
            resumedFromInterruption = true
        } else {
            let prof = loaded.profiles.first(where: { $0.id == loaded.activeProfileId }) ?? loaded.profiles[0]
            // Start brand-new players on Wordless Kishōtenketsu Voyage 1 ("First Wake"),
            // or place returning players directly into their next uncompleted voyage!
            let nextMission = MissionCatalog.all.first(where: { (prof.missionStars[$0.id] ?? 0) == 0 })
                ?? MissionCatalog.all[0]
            initialEngine = HarborSimulationEngine(mission: nextMission)
            if prof.kidsIconOnlyMode {
                initialEngine.peacefulTideEnabled = true
            }
        }

        initialEngine.calmTideEnabled = loaded.calmTidePreferred
        self.engine = initialEngine
        self.harbor = initialEngine.harbor
        self.isInterruptedResumeCushion = resumedFromInterruption
        self.isPaused = resumedFromInterruption
        self.hasTouchedOceanOnce = resumedFromInterruption

        MaritimeSoundEngine.shared.isMuted = !loaded.soundEnabled
        PelorusHapticsEngine.shared.isEnabled = loaded.hapticsEnabled

        syncSnapshotFromEngine()
        startSimulationLoop()
    }

    public var activeProfile: FamilyPlayerProfile {
        get {
            appState.profiles.first(where: { $0.id == appState.activeProfileId }) ?? appState.profiles[0]
        }
        set {
            if let idx = appState.profiles.firstIndex(where: { $0.id == newValue.id }) {
                appState.profiles[idx] = newValue
                store.save(appState)
            }
        }
    }

    public var selectedVessel: SimVesselEntity? {
        guard let id = selectedVesselId else { return nil }
        return vessels.first(where: { $0.id == id })
    }

    /// Show the Brass Pelorus Sighting Ring whenever fog/ghost contacts exist OR once the player reaches Voyage 3+!
    public var shouldShowBrassPelorus: Bool {
        if weather == .fog { return true }
        if vessels.contains(where: { $0.isGhostSignal || $0.isConcealedInFog }) { return true }
        if let m = engine.activeMission, m.id == "first-wake" || m.id == "twin-channels" {
            return false
        }
        return true
    }

    // MARK: - Settings & Family Profiles

    public func toggleSound() {
        appState.soundEnabled.toggle()
        MaritimeSoundEngine.shared.isMuted = !appState.soundEnabled
        store.save(appState)
    }

    public func toggleHaptics() {
        appState.hapticsEnabled.toggle()
        PelorusHapticsEngine.shared.isEnabled = appState.hapticsEnabled
        store.save(appState)
    }

    public func toggleCalmTide() {
        appState.calmTidePreferred.toggle()
        engine.calmTideEnabled = appState.calmTidePreferred
        store.save(appState)
        syncSnapshotFromEngine()
    }

    public func togglePeacefulTideBell() {
        registerFirstTouch()
        engine.peacefulTideEnabled.toggle()
        MaritimeSoundEngine.shared.play(.discoveryChime)
        syncSnapshotFromEngine()
    }

    public func toggleFastForward() {
        registerFirstTouch()
        engine.fastForwardEnabled.toggle()
        PelorusHapticsEngine.shared.playBrassPelorusDetent()
        syncSnapshotFromEngine()
    }

    public func triggerFiveSecondRewind() {
        registerFirstTouch()
        if engine.rewindFiveSeconds() {
            flushEngineAudio()
            syncSnapshotFromEngine()
        }
    }

    public func toggleKidsIconMode() {
        var prof = activeProfile
        prof.kidsIconOnlyMode.toggle()
        activeProfile = prof
        if prof.kidsIconOnlyMode {
            engine.peacefulTideEnabled = true
            syncSnapshotFromEngine()
        }
    }

    public func switchProfile(to profileId: UUID) {
        appState.activeProfileId = profileId
        store.save(appState)
    }

    public func addFamilyProfile(name: String, avatarSymbol: String, kidsMode: Bool) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let newProf = FamilyPlayerProfile(name: trimmed, avatarSymbol: avatarSymbol, kidsIconOnlyMode: kidsMode)
        appState.profiles.append(newProf)
        appState.activeProfileId = newProf.id
        store.save(appState)
    }

    public func saveSandboxScenario(_ config: SandboxConfiguration) {
        if let idx = appState.savedSandboxes.firstIndex(where: { $0.id == config.id }) {
            appState.savedSandboxes[idx] = config
        } else {
            appState.savedSandboxes.insert(config, at: 0)
        }
        store.save(appState)
    }

    // MARK: - <50ms Interruption Autosave & Gentle Resume Cushion

    public func handleScenePhaseChange(_ phase: ScenePhase) {
        switch phase {
        case .inactive, .background:
            if engine.outcome == .active {
                store.saveActiveVoyageSnapshot(engine.captureSnapshot())
            }
            isPaused = true
        case .active:
            break
        @unknown default:
            break
        }
    }

    public func resumeFromInterruptionCushion() {
        isInterruptedResumeCushion = false
        isPaused = false
        MaritimeSoundEngine.shared.playWaterDroplet(pitchFactor: 1.1)
    }

    // MARK: - Launching Voyages, Peaceful Harbors & Daily Tides

    public func startMission(_ mission: StoryMission, forcePeacefulTide: Bool = false) {
        let nextEngine = HarborSimulationEngine(mission: mission)
        if forcePeacefulTide || activeProfile.kidsIconOnlyMode {
            nextEngine.peacefulTideEnabled = true
        }
        nextEngine.calmTideEnabled = appState.calmTidePreferred
        store.clearActiveVoyageSnapshot()
        activateEngine(nextEngine)
    }

    public func startNextVoyageInArchipelago() {
        let all = MissionCatalog.all
        if let curr = engine.activeMission,
           let idx = all.firstIndex(where: { $0.id == curr.id }) {
            let next = all[(idx + 1) % all.count]
            startMission(next)
        } else {
            let next = all.first(where: { (activeProfile.missionStars[$0.id] ?? 0) == 0 }) ?? all[0]
            startMission(next)
        }
    }

    public func replayCurrentVoyage() {
        if let curr = engine.activeMission {
            startMission(curr, forcePeacefulTide: engine.peacefulTideEnabled)
        } else {
            startDailyChallenge()
        }
    }

    public func startPeacefulHarbor(harborId: String) {
        let config = SandboxConfiguration(
            title: "Peaceful Tide — \(HarborWorldCatalog.harbor(forId: harborId).name)",
            harborId: harborId,
            mode: .explorer,
            vesselCount: 5,
            weather: .clear,
            timeOfDay: .day,
            includeMarineWildlife: true,
            randomEmergencies: false,
            ghostRadarContacts: false,
            seed: UInt64(Date().timeIntervalSince1970)
        )
        let nextEngine = HarborSimulationEngine(sandbox: config)
        nextEngine.peacefulTideEnabled = true
        nextEngine.calmTideEnabled = appState.calmTidePreferred
        store.clearActiveVoyageSnapshot()
        activateEngine(nextEngine)
    }

    public func startSandbox(_ config: SandboxConfiguration) {
        let nextEngine = HarborSimulationEngine(sandbox: config)
        nextEngine.calmTideEnabled = appState.calmTidePreferred
        store.clearActiveVoyageSnapshot()
        activateEngine(nextEngine)
    }

    public func startDailyChallenge() {
        let nextEngine = HarborSimulationEngine.makeDailyChallenge()
        nextEngine.calmTideEnabled = appState.calmTidePreferred
        store.clearActiveVoyageSnapshot()
        activateEngine(nextEngine)
    }

    private func activateEngine(_ nextEngine: HarborSimulationEngine) {
        self.engine = nextEngine
        self.selectedVesselId = nil
        self.selectedWildlifeId = nil
        self.draggingSourceVesselId = nil
        self.activeDraftWakePoints = []
        self.hoveredDockIdDuringDrag = nil
        self.hoveredTowTargetVesselId = nil
        self.isInterruptedResumeCushion = false
        self.isPaused = false
        self.hasTouchedOceanOnce = true
        syncSnapshotFromEngine()
    }

    private func registerFirstTouch() {
        if !hasTouchedOceanOnce {
            hasTouchedOceanOnce = true
        }
        if isInterruptedResumeCushion {
            resumeFromInterruptionCushion()
        }
    }

    // MARK: - Direct Capacitive Touch Verbs (Tap, Double-Tap Yield, Wake-Paint, Tug Towline, Brass Pelorus)

    public func handleTappedVessel(_ id: UUID) {
        registerFirstTouch()
        selectedWildlifeId = nil
        selectedVesselId = id
        _ = engine.inspectOrDiscoverVessel(id: id)
        persistEngineDiscoveries()
        flushEngineAudio()
        syncSnapshotFromEngine()
    }

    public func handleDoubleTappedVessel(_ id: UUID) {
        registerFirstTouch()
        engine.triggerYieldHorn(vesselId: id)
        flushEngineAudio()
        syncSnapshotFromEngine()
    }

    public func handleTappedWildlife(_ id: UUID) {
        registerFirstTouch()
        selectedVesselId = nil
        selectedWildlifeId = id
        _ = engine.discoverWildlife(id: id)
        persistEngineDiscoveries()
        flushEngineAudio()
        syncSnapshotFromEngine()
    }

    /// Two-Tap Assistive / Switch Control Routing: Tap Ship -> Tap Physical Pier in Water!
    public func handleTappedDock(_ dockId: String) {
        registerFirstTouch()
        if let vId = selectedVesselId {
            engine.assignVessel(vId, toDock: dockId)
            flushEngineAudio()
            syncSnapshotFromEngine()
        }
    }

    public func handleTappedWater(_ point: HarborMeterPoint) {
        registerFirstTouch()
        spawnWaterRipple(at: point)
        MaritimeSoundEngine.shared.playWaterDroplet(pitchFactor: 0.92 + Double((abs(Int(point.x)) % 25)) * 0.01)

        if selectedWildlifeId != nil {
            engine.sendEntityToWaterPoint(vesselId: nil, animalId: selectedWildlifeId, point: point)
            syncSnapshotFromEngine()
        }
    }

    public func beginWakeOrTowDrag(fromVesselId vesselId: UUID, startPoint: HarborMeterPoint) {
        registerFirstTouch()
        selectedVesselId = vesselId
        selectedWildlifeId = nil
        draggingSourceVesselId = vesselId
        activeDraftWakePoints = [startPoint]
        hoveredDockIdDuringDrag = nil
        hoveredTowTargetVesselId = nil
        PelorusHapticsEngine.shared.playWakeSplineTick(intensity: 0.35)
    }

    public func updateWakeOrTowDrag(
        currentPoint: HarborMeterPoint,
        hoveredDockId: String?,
        hoveredTargetVesselId: UUID?
    ) {
        guard let sourceId = draggingSourceVesselId else { return }
        if let last = activeDraftWakePoints.last {
            if last.distance(to: currentPoint) >= 8.5 {
                activeDraftWakePoints.append(currentPoint)
                PelorusHapticsEngine.shared.playWakeSplineTick(intensity: 0.20)
            }
        } else {
            activeDraftWakePoints = [currentPoint]
        }

        if hoveredDockId != hoveredDockIdDuringDrag, hoveredDockId != nil {
            PelorusHapticsEngine.shared.playWakeSplineTick(intensity: 0.48)
        }
        hoveredDockIdDuringDrag = hoveredDockId

        if sourceId == engine.playerCutterId,
           let targetId = hoveredTargetVesselId,
           targetId != sourceId {
            if hoveredTowTargetVesselId != targetId {
                PelorusHapticsEngine.shared.playWakeSplineTick(intensity: 0.52)
            }
            hoveredTowTargetVesselId = targetId
        } else {
            hoveredTowTargetVesselId = nil
        }
    }

    public func finishWakeOrTowDrag(
        finalDockId: String?,
        finalTowTargetVesselId: UUID?
    ) {
        defer {
            draggingSourceVesselId = nil
            activeDraftWakePoints = []
            hoveredDockIdDuringDrag = nil
            hoveredTowTargetVesselId = nil
        }
        guard let sourceId = draggingSourceVesselId else { return }

        // Check if player dragged a braided yellow towline from the Tugboat onto another vessel!
        if sourceId == engine.playerCutterId,
           let towTarget = finalTowTargetVesselId ?? hoveredTowTargetVesselId,
           towTarget != sourceId {
            engine.dispatchTowline(fromTugId: sourceId, toTargetVesselId: towTarget)
            flushEngineAudio()
            syncSnapshotFromEngine()
            return
        }

        // Or if player dragged FROM a disabled drifting ship onto the Tugboat, dispatch tug rescue intuitively!
        if let sourceVessel = vessels.first(where: { $0.id == sourceId }),
           sourceVessel.state == .disabledDrifting {
            engine.dispatchRescue(toDistressedVesselId: sourceId)
            flushEngineAudio()
            syncSnapshotFromEngine()
            return
        }

        guard !activeDraftWakePoints.isEmpty else { return }
        engine.assignWakePath(
            vesselId: sourceId,
            rawPoints: activeDraftWakePoints,
            targetDockId: finalDockId ?? hoveredDockIdDuringDrag
        )
        flushEngineAudio()
        syncSnapshotFromEngine()
    }

    public func scrubBrassPelorus(toBearingDegrees bearing: Double, activelySweeping: Bool) {
        registerFirstTouch()
        let normalized = PelorusBeamResolver.normalizeDegrees(bearing)
        let bucket = Int((normalized / 5.0).rounded())
        if bucket != lastPelorusDetentBucket && activelySweeping {
            lastPelorusDetentBucket = bucket
            PelorusHapticsEngine.shared.playBrassPelorusDetent()
        }
        engine.setPelorusBearing(normalized, activelySweeping: activelySweeping)
        flushEngineAudio()
        syncSnapshotFromEngine()
    }

    /// VoiceOver / Accessibility Direct Helpers
    public func voiceOverRouteVesselToMatchingDock(_ vesselId: UUID) {
        guard let v = vessels.first(where: { $0.id == vesselId }) else { return }
        if v.state == .disabledDrifting {
            engine.dispatchRescue(toDistressedVesselId: vesselId)
        } else if let matchingDock = harbor.docks.first(where: { $0.category == v.requiredDockCategory }) ?? harbor.docks.first {
            engine.assignVessel(vesselId, toDock: matchingDock.id)
        }
        flushEngineAudio()
        syncSnapshotFromEngine()
    }

    public func voiceOverAimPelorus(at vesselId: UUID) {
        guard let v = vessels.first(where: { $0.id == vesselId }) else { return }
        let brg = GeospatialMath.bearingDegrees(from: HarborMeterPoint(x: 0, z: -135), to: v.position)
        scrubBrassPelorus(toBearingDegrees: brg, activelySweeping: true)
    }

    private func spawnWaterRipple(at point: HarborMeterPoint) {
        waterRipples.append(WaterTouchRipple(id: UUID(), point: point, birthTime: engine.elapsedSeconds))
        if waterRipples.count > 6 {
            waterRipples.removeFirst(waterRipples.count - 6)
        }
    }

    // MARK: - 30 Hz Deterministic Loop

    private func startSimulationLoop() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.tick()
            }
        }
    }

    private func tick() {
        guard !isPaused else { return }
        let prevOutcome = engine.outcome
        let prevCompleted = engine.completedObjectives

        engine.step(deltaTime: 1.0 / 30.0)
        simTickCounter &+= 1

        // Expire old water ripples (>1.4s)
        let now = engine.elapsedSeconds
        waterRipples.removeAll { now - $0.birthTime > 1.4 }

        if engine.completedObjectives > prevCompleted && !activeProfile.hasCompletedFirstDocking {
            var prof = activeProfile
            prof.hasCompletedFirstDocking = true
            activeProfile = prof
        }

        persistEngineDiscoveries()
        flushEngineAudio()

        if prevOutcome == .active, case .victory(let stars, _) = engine.outcome {
            store.clearActiveVoyageSnapshot()
            recordSessionVictory(stars: stars)
        }

        syncSnapshotFromEngine()
    }

    private func persistEngineDiscoveries() {
        guard !engine.newlyDiscoveredVesselIds.isEmpty || !engine.newlyDiscoveredWildlife.isEmpty else {
            return
        }
        var prof = activeProfile
        var changed = false
        for vid in engine.newlyDiscoveredVesselIds where !prof.discoveredVesselIds.contains(vid) {
            prof.discoveredVesselIds.insert(vid)
            prof.careerXP += 25
            changed = true
        }
        for sp in engine.newlyDiscoveredWildlife where !prof.discoveredWildlife.contains(sp) {
            prof.discoveredWildlife.insert(sp)
            prof.careerXP += 30
            changed = true
        }
        if changed {
            activeProfile = prof
        }
    }

    private func recordSessionVictory(stars: Int) {
        var prof = activeProfile
        if let mission = engine.activeMission {
            let prev = prof.missionStars[mission.id] ?? 0
            if stars > prev {
                prof.missionStars[mission.id] = stars
            }
            prof.careerXP += mission.xpReward
        } else {
            let dateKey = DeterministicRNG.dailyDateCode()
            let prevBest = prof.dailyBestScores[dateKey] ?? 0
            if engine.score > prevBest {
                prof.dailyBestScores[dateKey] = engine.score
            }
            prof.careerXP += 150
        }
        activeProfile = prof
    }

    private func flushEngineAudio() {
        for ev in engine.drainAudioEvents() {
            MaritimeSoundEngine.shared.play(ev)
        }
    }

    private func syncSnapshotFromEngine() {
        harbor = engine.harbor
        mode = engine.mode
        weather = engine.weather
        timeOfDay = engine.timeOfDay
        peacefulTideEnabled = engine.peacefulTideEnabled
        calmTideEnabled = engine.calmTideEnabled
        fastForwardEnabled = engine.fastForwardEnabled
        canRewind = engine.canRewind
        vessels = engine.vessels
        wildlife = engine.wildlife
        towlines = engine.towlines
        warnings = engine.activeWarnings
        upcomingForecast = engine.upcomingForecast
        pelorus = engine.pelorus
        score = engine.score
        completedObjectives = engine.completedObjectives
        targetObjectives = engine.targetObjectives
        statusBanner = engine.statusBanner
        outcome = engine.outcome
        isEndlessSandbox = engine.isEndlessSandbox
        activeMissionTitle = engine.activeMission?.title ?? (engine.isEndlessSandbox ? engine.harbor.name : "Daily Tide")
    }
}
