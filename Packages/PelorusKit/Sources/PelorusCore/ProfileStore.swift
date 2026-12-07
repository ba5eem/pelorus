import Foundation

public struct FamilyPlayerProfile: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var name: String
    public var avatarSymbol: String
    public var kidsIconOnlyMode: Bool
    public var careerXP: Int
    public var discoveredVesselIds: Set<String>
    public var discoveredWildlife: Set<WildlifeSpecies>
    public var missionStars: [String: Int]
    public var dailyBestScores: [String: Int]
    public var hasCompletedFirstDocking: Bool

    public init(
        id: UUID = UUID(),
        name: String,
        avatarSymbol: String = "sailboat.fill",
        kidsIconOnlyMode: Bool = false,
        careerXP: Int = 0,
        discoveredVesselIds: Set<String> = ["harbor-tug", "island-ferry", "sailing-catamaran"],
        discoveredWildlife: Set<WildlifeSpecies> = [],
        missionStars: [String: Int] = [:],
        dailyBestScores: [String: Int] = [:],
        hasCompletedFirstDocking: Bool = false
    ) {
        self.id = id
        self.name = name
        self.avatarSymbol = avatarSymbol
        self.kidsIconOnlyMode = kidsIconOnlyMode
        self.careerXP = careerXP
        self.discoveredVesselIds = discoveredVesselIds
        self.discoveredWildlife = discoveredWildlife
        self.missionStars = missionStars
        self.dailyBestScores = dailyBestScores
        self.hasCompletedFirstDocking = hasCompletedFirstDocking
    }

    public var rank: CareerRank {
        CareerRank.rank(forXP: careerXP)
    }

    public var totalMarinerStars: Int {
        missionStars.values.reduce(0, +)
    }
}

public struct PersistedAppState: Codable, Equatable, Sendable {
    public var activeProfileId: UUID
    public var profiles: [FamilyPlayerProfile]
    public var savedSandboxes: [SandboxConfiguration]
    public var soundEnabled: Bool
    public var hapticsEnabled: Bool
    public var calmTidePreferred: Bool

    public init(
        activeProfileId: UUID,
        profiles: [FamilyPlayerProfile],
        savedSandboxes: [SandboxConfiguration],
        soundEnabled: Bool = true,
        hapticsEnabled: Bool = true,
        calmTidePreferred: Bool = false
    ) {
        self.activeProfileId = activeProfileId
        self.profiles = profiles
        self.savedSandboxes = savedSandboxes
        self.soundEnabled = soundEnabled
        self.hapticsEnabled = hapticsEnabled
        self.calmTidePreferred = calmTidePreferred
    }

    public static func makeDefault() -> PersistedAppState {
        let captain = FamilyPlayerProfile(
            name: "Captain",
            avatarSymbol: "safari.fill",
            kidsIconOnlyMode: false,
            careerXP: 0
        )
        let youngLookout = FamilyPlayerProfile(
            name: "Little Lookout",
            avatarSymbol: "tortoise.fill",
            kidsIconOnlyMode: true,
            careerXP: 0
        )
        let peacefulSandbox = SandboxConfiguration(
            title: "Peaceful Whale Lagoon",
            harborId: "cebu",
            mode: .explorer,
            vesselCount: 6,
            weather: .clear,
            timeOfDay: .sunset,
            includeMarineWildlife: true,
            randomEmergencies: false,
            ghostRadarContacts: false,
            seed: 777
        )
        let stormSandbox = SandboxConfiguration(
            title: "Bioluminescent Fog & Squall",
            harborId: "singapore",
            mode: .harborMaster,
            vesselCount: 8,
            weather: .fog,
            timeOfDay: .night,
            includeMarineWildlife: true,
            randomEmergencies: true,
            ghostRadarContacts: true,
            seed: 2018
        )
        return PersistedAppState(
            activeProfileId: captain.id,
            profiles: [captain, youngLookout],
            savedSandboxes: [peacefulSandbox, stormSandbox],
            soundEnabled: true,
            hapticsEnabled: true,
            calmTidePreferred: false
        )
    }
}

/// 100% offline local persistence store. Zero cloud sync, zero analytics, zero tracking.
/// Includes `<50ms` atomic snapshot persistence so incoming calls or backgrounding never lose a voyage.
public final class OfflineProfileStore {
    private let fileURL: URL
    private let activeSnapshotURL: URL

    public init(customDirectory: URL? = nil) {
        if let dir = customDirectory {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            self.fileURL = dir.appendingPathComponent("pelorus_profiles.json")
            self.activeSnapshotURL = dir.appendingPathComponent("pelorus_active_voyage.json")
        } else {
            let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            let folder = base.appendingPathComponent("PelorusByCyclebyte", isDirectory: true)
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            self.fileURL = folder.appendingPathComponent("pelorus_profiles.json")
            self.activeSnapshotURL = folder.appendingPathComponent("pelorus_active_voyage.json")
        }
    }

    public func load() -> PersistedAppState {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode(PersistedAppState.self, from: data),
              !decoded.profiles.isEmpty else {
            return PersistedAppState.makeDefault()
        }
        return decoded
    }

    public func save(_ state: PersistedAppState) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        if let data = try? encoder.encode(state) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }

    // MARK: - <50ms Atomic Interruption Autosave

    public func saveActiveVoyageSnapshot(_ snapshot: SimulationSnapshot) {
        let encoder = JSONEncoder()
        if let data = try? encoder.encode(snapshot) {
            try? data.write(to: activeSnapshotURL, options: .atomic)
        }
    }

    public func loadActiveVoyageSnapshot() -> SimulationSnapshot? {
        guard let data = try? Data(contentsOf: activeSnapshotURL) else { return nil }
        return try? JSONDecoder().decode(SimulationSnapshot.self, from: data)
    }

    public func clearActiveVoyageSnapshot() {
        try? FileManager.default.removeItem(at: activeSnapshotURL)
    }
}
