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

    public init(
        id: UUID = UUID(),
        name: String,
        avatarSymbol: String = "sailboat.fill",
        kidsIconOnlyMode: Bool = false,
        careerXP: Int = 0,
        discoveredVesselIds: Set<String> = ["harbor-tug", "island-ferry", "sailing-catamaran"],
        discoveredWildlife: Set<WildlifeSpecies> = [],
        missionStars: [String: Int] = [:],
        dailyBestScores: [String: Int] = [:]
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
    }

    public var rank: CareerRank {
        CareerRank.rank(forXP: careerXP)
    }
}

public struct PersistedAppState: Codable, Equatable, Sendable {
    public var activeProfileId: UUID
    public var profiles: [FamilyPlayerProfile]
    public var savedSandboxes: [SandboxConfiguration]
    public var soundEnabled: Bool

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
            vesselCount: 8,
            weather: .clear,
            timeOfDay: .sunset,
            includeMarineWildlife: true,
            randomEmergencies: false,
            ghostRadarContacts: false,
            seed: 777
        )
        let chaosSandbox = SandboxConfiguration(
            title: "Midnight Typhoon Rush",
            harborId: "singapore",
            mode: .harborMaster,
            vesselCount: 16,
            weather: .storm,
            timeOfDay: .night,
            includeMarineWildlife: false,
            randomEmergencies: true,
            ghostRadarContacts: true,
            seed: 2018
        )
        return PersistedAppState(
            activeProfileId: captain.id,
            profiles: [captain, youngLookout],
            savedSandboxes: [peacefulSandbox, chaosSandbox],
            soundEnabled: true
        )
    }
}

/// 100% offline local persistence store. Zero cloud sync, zero analytics, zero tracking.
public final class OfflineProfileStore {
    private let fileURL: URL

    public init(customDirectory: URL? = nil) {
        if let dir = customDirectory {
            self.fileURL = dir.appendingPathComponent("pelorus_profiles.json")
        } else {
            let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            let folder = base.appendingPathComponent("PelorusByCyclebyte", isDirectory: true)
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            self.fileURL = folder.appendingPathComponent("pelorus_profiles.json")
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
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        if let data = try? encoder.encode(state) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }
}
