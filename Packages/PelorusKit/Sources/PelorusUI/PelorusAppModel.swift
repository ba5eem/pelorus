import Foundation
import Combine
import PelorusCore

@MainActor
public final class PelorusAppModel: ObservableObject {
    private let store = OfflineProfileStore()

    @Published public var appState: PersistedAppState
    @Published public var isInActiveSession: Bool = false
    @Published public var isPaused: Bool = false
    @Published public var perspective: ViewingPerspective = .classic

    @Published public var selectedVesselId: UUID?
    @Published public var selectedWildlifeId: UUID?

    // Published simulation snapshot properties for crisp SwiftUI reactivity
    @Published public private(set) var vessels: [SimVesselEntity] = []
    @Published public private(set) var wildlife: [MarineAnimalEntity] = []
    @Published public private(set) var warnings: [CPAResult] = []
    @Published public private(set) var harbor: HarborEnvironment
    @Published public private(set) var mode: GameMode = .explorer
    @Published public private(set) var weather: WeatherCondition = .clear
    @Published public private(set) var timeOfDay: TimeOfDay = .day
    @Published public private(set) var score: Int = 0
    @Published public private(set) var completedObjectives: Int = 0
    @Published public private(set) var targetObjectives: Int = 6
    @Published public private(set) var statusBanner: String = ""
    @Published public private(set) var outcome: SessionOutcome = .active
    @Published public private(set) var isEndlessSandbox: Bool = true
    @Published public private(set) var enforceThreeMileFilter: Bool = false
    @Published public private(set) var ituShardScannerEnabled: Bool = true
    @Published public private(set) var simTickCounter: Int = 0

    public private(set) var engine: HarborSimulationEngine
    private var timer: Timer?

    public init() {
        let loaded = store.load()
        self.appState = loaded
        let attractSandbox = SandboxConfiguration(
            title: "Living Ocean Backdrop",
            harborId: "honolulu",
            mode: .explorer,
            vesselCount: 8,
            weather: .clear,
            timeOfDay: .sunset,
            includeMarineWildlife: true,
            randomEmergencies: false,
            ghostRadarContacts: false,
            seed: 2026
        )
        let initialEngine = HarborSimulationEngine(sandbox: attractSandbox)
        self.engine = initialEngine
        self.harbor = initialEngine.harbor
        MaritimeSoundEngine.shared.isMuted = !loaded.soundEnabled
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

    public func toggleSound() {
        appState.soundEnabled.toggle()
        MaritimeSoundEngine.shared.isMuted = !appState.soundEnabled
        store.save(appState)
    }

    public func toggleKidsIconMode() {
        var prof = activeProfile
        prof.kidsIconOnlyMode.toggle()
        activeProfile = prof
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

    // MARK: - Launching Game Sessions

    public func startQuickMode(_ chosenMode: GameMode, harborId: String = "honolulu") {
        let config = SandboxConfiguration(
            title: "\(chosenMode.rawValue) — \(HarborWorldCatalog.harbor(forId: harborId).name)",
            harborId: harborId,
            mode: chosenMode,
            vesselCount: chosenMode == .explorer ? 9 : 8,
            weather: .clear,
            timeOfDay: chosenMode == .commandCenter ? .night : .day,
            includeMarineWildlife: true,
            randomEmergencies: chosenMode == .coastGuard,
            ghostRadarContacts: chosenMode == .commandCenter,
            seed: UInt64(Date().timeIntervalSince1970)
        )
        let nextEngine = HarborSimulationEngine(sandbox: config)
        activateEngine(nextEngine, enterSession: true)
    }

    public func startMission(_ mission: StoryMission) {
        let nextEngine = HarborSimulationEngine(mission: mission)
        activateEngine(nextEngine, enterSession: true)
    }

    public func startSandbox(_ config: SandboxConfiguration) {
        let nextEngine = HarborSimulationEngine(sandbox: config)
        activateEngine(nextEngine, enterSession: true)
    }

    public func startDailyChallenge() {
        let nextEngine = HarborSimulationEngine.makeDailyChallenge()
        activateEngine(nextEngine, enterSession: true)
    }

    public func returnToTitleOcean() {
        isInActiveSession = false
        isPaused = false
        selectedVesselId = nil
        selectedWildlifeId = nil
        let backdrop = SandboxConfiguration(
            title: "Living Ocean Backdrop",
            harborId: harbor.id,
            mode: .explorer,
            vesselCount: 8,
            weather: .clear,
            timeOfDay: .sunset,
            includeMarineWildlife: true,
            randomEmergencies: false,
            ghostRadarContacts: false,
            seed: 2026
        )
        activateEngine(HarborSimulationEngine(sandbox: backdrop), enterSession: false)
    }

    private func activateEngine(_ nextEngine: HarborSimulationEngine, enterSession: Bool) {
        self.engine = nextEngine
        self.selectedVesselId = nil
        self.selectedWildlifeId = nil
        self.isPaused = false
        self.isInActiveSession = enterSession
        syncSnapshotFromEngine()
    }

    // MARK: - Interactive Tap & Command Routing

    public func handleTappedVessel(_ id: UUID) {
        selectedWildlifeId = nil
        selectedVesselId = id
        _ = engine.inspectOrDiscoverVessel(id: id)
        persistEngineDiscoveries()
        flushEngineAudio()
        syncSnapshotFromEngine()
    }

    public func handleTappedWildlife(_ id: UUID) {
        selectedVesselId = nil
        selectedWildlifeId = id
        _ = engine.discoverWildlife(id: id)
        persistEngineDiscoveries()
        flushEngineAudio()
        syncSnapshotFromEngine()
    }

    public func handleTappedDock(_ dockId: String) {
        if let vId = selectedVesselId {
            engine.assignVessel(vId, toDock: dockId)
            flushEngineAudio()
            syncSnapshotFromEngine()
        }
    }

    public func handleTappedWater(_ point: HarborMeterPoint) {
        if mode == .explorer && selectedVesselId == nil && selectedWildlifeId == nil {
            return
        }
        engine.sendEntityToWaterPoint(vesselId: selectedVesselId, animalId: selectedWildlifeId, point: point)
        syncSnapshotFromEngine()
    }

    public func dispatchRescueToSelected() {
        guard let vId = selectedVesselId else { return }
        engine.dispatchRescue(toDistressedVesselId: vId)
        flushEngineAudio()
        syncSnapshotFromEngine()
    }

    public func submitCommandVerdictForSelected(markAsReal: Bool) {
        guard let vId = selectedVesselId else { return }
        engine.submitCommandVerdict(vesselId: vId, markAsReal: markAsReal)
        if !engine.vessels.contains(where: { $0.id == vId }) {
            selectedVesselId = engine.vessels.first?.id
        }
        flushEngineAudio()
        syncSnapshotFromEngine()
    }

    public func setEnvironmentTime(_ nextTime: TimeOfDay) {
        engine.timeOfDay = nextTime
        syncSnapshotFromEngine()
    }

    public func setEnvironmentWeather(_ nextWeather: WeatherCondition) {
        engine.weather = nextWeather
        syncSnapshotFromEngine()
    }

    public func toggleThreeMileFilter() {
        engine.enforceThreeMileFilter.toggle()
        syncSnapshotFromEngine()
    }

    public func toggleShardScanner() {
        engine.ituShardScannerEnabled.toggle()
        syncSnapshotFromEngine()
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
        engine.step(deltaTime: 1.0 / 30.0)
        simTickCounter &+= 1

        persistEngineDiscoveries()
        if isInActiveSession {
            flushEngineAudio()
        }

        if prevOutcome == .active, case .victory(let stars, _) = engine.outcome {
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
        vessels = engine.vessels
        wildlife = engine.wildlife
        warnings = engine.activeWarnings
        score = engine.score
        completedObjectives = engine.completedObjectives
        targetObjectives = engine.targetObjectives
        statusBanner = engine.statusBanner
        outcome = engine.outcome
        isEndlessSandbox = engine.isEndlessSandbox
        enforceThreeMileFilter = engine.enforceThreeMileFilter
        ituShardScannerEnabled = engine.ituShardScannerEnabled
    }
}
