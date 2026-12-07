import Foundation

public enum GameMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case explorer = "Explorer"
    case coastGuard = "Coast Guard"
    case harborMaster = "Harbor Master"
    case commandCenter = "Command Center"

    public var id: String { rawValue }

    public var subtitle: String {
        switch self {
        case .explorer:
            return "Discover ships, whales, and hidden shipwrecks at your own pace. No timers or game over."
        case .coastGuard:
            return "Rescue drifting boats in storms, reunite marine wildlife, and respond to emergencies."
        case .harborMaster:
            return "Assign piers, coordinate tugboats, and prevent collisions in busy global ports."
        case .commandCenter:
            return "Decode real !AIVDM radio frames, unmask ghost contacts, and master radar filters."
        }
    }

    public var sfSymbol: String {
        switch self {
        case .explorer: return "binoculars.fill"
        case .coastGuard: return "lifepreserver.fill"
        case .harborMaster: return "anchor.circle.fill"
        case .commandCenter: return "dot.radiowaves.left.and.right"
        }
    }

    public var audienceBadge: String {
        switch self {
        case .explorer: return "Ages 4+ · Peaceful Discovery"
        case .coastGuard: return "Action & Rescue"
        case .harborMaster: return "Strategy & High Score"
        case .commandCenter: return "Advanced Telemetry Sim"
        }
    }
}

public enum ViewingPerspective: String, Codable, CaseIterable, Identifiable, Sendable {
    case classic = "Classic"
    case observationTower = "Tower 360°"
    case tabletopAR = "Tabletop AR"

    public var id: String { rawValue }

    public var sfSymbol: String {
        switch self {
        case .classic: return "ipad.landscape"
        case .observationTower: return "light.beacon.max.fill"
        case .tabletopAR: return "arkit"
        }
    }

    public var caption: String {
        switch self {
        case .classic: return "Play directly on screen with touch orbit & zoom"
        case .observationTower: return "360° lookout view from the harbor tower"
        case .tabletopAR: return "Place a miniature living harbor on your floor or table"
        }
    }
}

public enum WeatherCondition: String, Codable, CaseIterable, Identifiable, Sendable {
    case clear = "Clear"
    case fog = "Fog"
    case storm = "Storm"
    case snow = "Polar Snow"

    public var id: String { rawValue }

    public var sfSymbol: String {
        switch self {
        case .clear: return "sun.max.fill"
        case .fog: return "cloud.fog.fill"
        case .storm: return "cloud.bolt.rain.fill"
        case .snow: return "snowflake"
        }
    }
}

public enum TimeOfDay: String, Codable, CaseIterable, Identifiable, Sendable {
    case day = "Day"
    case sunset = "Sunset"
    case night = "Night"

    public var id: String { rawValue }

    public var sfSymbol: String {
        switch self {
        case .day: return "sun.min.fill"
        case .sunset: return "sunset.fill"
        case .night: return "moon.stars.fill"
        }
    }
}

public enum MissionDifficulty: String, Codable, CaseIterable, Sendable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
}

public enum SpecialMissionMechanic: String, Codable, Equatable, Sendable {
    case standard
    case kishotenketsuFirstWake
    case findingMamaWhale
    case lostTreasureHunt
    case perfectStormRescue
    case ghostShipInvestigation
    case giantContainerArrival
}

public struct StoryMission: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let storyHook: String
    public let mode: GameMode
    public let harborId: String
    public let difficulty: MissionDifficulty
    public let durationMinutes: Int
    public let weather: WeatherCondition
    public let timeOfDay: TimeOfDay
    public let targetGoalCount: Int
    public let unlockRank: CareerRank
    public let specialMechanic: SpecialMissionMechanic
    public let xpReward: Int
}

public struct SandboxConfiguration: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var title: String
    public var harborId: String
    public var mode: GameMode
    public var vesselCount: Int
    public var weather: WeatherCondition
    public var timeOfDay: TimeOfDay
    public var includeMarineWildlife: Bool
    public var randomEmergencies: Bool
    public var ghostRadarContacts: Bool
    public var seed: UInt64

    public init(
        id: UUID = UUID(),
        title: String = "My Ocean Scenario",
        harborId: String = "cebu",
        mode: GameMode = .explorer,
        vesselCount: Int = 7,
        weather: WeatherCondition = .clear,
        timeOfDay: TimeOfDay = .sunset,
        includeMarineWildlife: Bool = true,
        randomEmergencies: Bool = false,
        ghostRadarContacts: Bool = false,
        seed: UInt64 = 20261206
    ) {
        self.id = id
        self.title = title
        self.harborId = harborId
        self.mode = mode
        self.vesselCount = vesselCount
        self.weather = weather
        self.timeOfDay = timeOfDay
        self.includeMarineWildlife = includeMarineWildlife
        self.randomEmergencies = randomEmergencies
        self.ghostRadarContacts = ghostRadarContacts
        self.seed = seed
    }
}

/// Twenty-five handcrafted voyages structured around wordless Kishōtenketsu progression across 6 global harbors.
public enum MissionCatalog {
    public static let all: [StoryMission] = [
        // MARK: - Act I: Wordless Kishōtenketsu Opening Sequence (5s -> 5m Onboarding)
        StoryMission(
            id: "first-wake",
            title: "First Wake at Sand Island",
            storyHook: "Draw a seafoam wake from the Island Ferry to the glowing Circle Quay, and tap the leaping dolphins!",
            mode: .harborMaster,
            harborId: "honolulu",
            difficulty: .beginner,
            durationMinutes: 2,
            weather: .clear,
            timeOfDay: .day,
            targetGoalCount: 3,
            unlockRank: .cadet,
            specialMechanic: .kishotenketsuFirstWake,
            xpReward: 100
        ),
        StoryMission(
            id: "twin-channels",
            title: "Reef Bend Duet",
            storyHook: "Carve smooth non-crossing wakes around the turquoise coral shoal for ferries (●) and cargo feeders (▲).",
            mode: .harborMaster,
            harborId: "cebu",
            difficulty: .beginner,
            durationMinutes: 3,
            weather: .clear,
            timeOfDay: .day,
            targetGoalCount: 4,
            unlockRank: .cadet,
            specialMechanic: .standard,
            xpReward: 110
        ),
        StoryMission(
            id: "mist-on-the-sound",
            title: "Mist Over the Sound",
            storyHook: "Silver fog hides incoming contacts. Spin the Brass Pelorus Ring below to reveal real AIS hulls and dissolve cliff ghosts!",
            mode: .commandCenter,
            harborId: "honolulu",
            difficulty: .beginner,
            durationMinutes: 3,
            weather: .fog,
            timeOfDay: .day,
            targetGoalCount: 4,
            unlockRank: .cadet,
            specialMechanic: .ghostShipInvestigation,
            xpReward: 140
        ),
        StoryMission(
            id: "squall-towline",
            title: "Hawser in the Squall",
            storyHook: "Drag a braided yellow towline from your Coast Guard Tug (✚) onto drifting boats before the swell reaches the reef.",
            mode: .coastGuard,
            harborId: "cebu",
            difficulty: .beginner,
            durationMinutes: 3,
            weather: .storm,
            timeOfDay: .sunset,
            targetGoalCount: 3,
            unlockRank: .cadet,
            specialMechanic: .perfectStormRescue,
            xpReward: 150
        ),
        StoryMission(
            id: "bioluminescent-watch",
            title: "Starlight Bioluminescence",
            storyHook: "Paint glowing bioluminescent wakes beneath the lighthouse beam as fog, tugs, and night ferries converge.",
            mode: .harborMaster,
            harborId: "norway",
            difficulty: .intermediate,
            durationMinutes: 4,
            weather: .clear,
            timeOfDay: .night,
            targetGoalCount: 5,
            unlockRank: .cadet,
            specialMechanic: .standard,
            xpReward: 170
        ),

        // MARK: - 5 Signature Story Voyages
        StoryMission(
            id: "finding-mama",
            title: "Finding Mama",
            storyHook: "A baby humpback calf wandered into the Honolulu ferry lane. Guide the calf back to its singing mother while keeping nearby boats clear.",
            mode: .coastGuard,
            harborId: "honolulu",
            difficulty: .beginner,
            durationMinutes: 3,
            weather: .clear,
            timeOfDay: .day,
            targetGoalCount: 1,
            unlockRank: .cadet,
            specialMechanic: .findingMamaWhale,
            xpReward: 120
        ),
        StoryMission(
            id: "lost-treasure",
            title: "Lost Treasure",
            storyHook: "Follow mysterious sonar pings across Cebu's turquoise reefs to uncover a historic 17th-century shipwreck and meet sea turtles.",
            mode: .explorer,
            harborId: "cebu",
            difficulty: .beginner,
            durationMinutes: 5,
            weather: .clear,
            timeOfDay: .sunset,
            targetGoalCount: 5,
            unlockRank: .cadet,
            specialMechanic: .lostTreasureHunt,
            xpReward: 120
        ),
        StoryMission(
            id: "the-perfect-storm",
            title: "The Perfect Storm",
            storyHook: "A coastal fishing boat has lost engine power in a thunderstorm. Dispatch your cutter before storm swells push it onto the headland rocks.",
            mode: .coastGuard,
            harborId: "honolulu",
            difficulty: .intermediate,
            durationMinutes: 5,
            weather: .storm,
            timeOfDay: .night,
            targetGoalCount: 3,
            unlockRank: .cadet,
            specialMechanic: .perfectStormRescue,
            xpReward: 180
        ),
        StoryMission(
            id: "the-ghost-ship",
            title: "The Ghost Ship",
            storyHook: "Mysterious vessels are appearing on harbor radar in heavy fog. Inspect their 168-bit !AIVDM checksums to unmask false contacts while clearing real ships.",
            mode: .commandCenter,
            harborId: "honolulu",
            difficulty: .advanced,
            durationMinutes: 8,
            weather: .fog,
            timeOfDay: .night,
            targetGoalCount: 6,
            unlockRank: .cadet,
            specialMechanic: .ghostShipInvestigation,
            xpReward: 240
        ),
        StoryMission(
            id: "the-giant-arrival",
            title: "The Giant Arrival",
            storyHook: "A 399-meter Ultra-Large Container Giant is approaching the harbor. Clear crossing traffic, escort it with tugs, and berth it safely.",
            mode: .harborMaster,
            harborId: "honolulu",
            difficulty: .advanced,
            durationMinutes: 10,
            weather: .clear,
            timeOfDay: .sunset,
            targetGoalCount: 6,
            unlockRank: .cadet,
            specialMechanic: .giantContainerArrival,
            xpReward: 250
        ),

        // MARK: - 15 World Progression Missions
        StoryMission(
            id: "aloha-morning-watch",
            title: "Morning Watch at Sand Island",
            storyHook: "Greet the sunrise fleet in Honolulu, sound ship horns, and log four new vessels into your Maritime Encyclopedia.",
            mode: .explorer,
            harborId: "honolulu",
            difficulty: .beginner,
            durationMinutes: 3,
            weather: .clear,
            timeOfDay: .day,
            targetGoalCount: 4,
            unlockRank: .cadet,
            specialMechanic: .standard,
            xpReward: 90
        ),
        StoryMission(
            id: "cebu-ferry-rush",
            title: "Island Ferry Commute",
            storyHook: "Fast catamarans and cargo feeders converge on Cebu's reef channels. Route five ships cleanly to their matching piers.",
            mode: .harborMaster,
            harborId: "cebu",
            difficulty: .beginner,
            durationMinutes: 4,
            weather: .clear,
            timeOfDay: .day,
            targetGoalCount: 5,
            unlockRank: .cadet,
            specialMechanic: .standard,
            xpReward: 140
        ),
        StoryMission(
            id: "sanctuary-safari",
            title: "Sanctuary Reef Safari",
            storyHook: "Spot spinner dolphins, green sea turtles, and traditional island vessels across Nalusuan Lagoon.",
            mode: .explorer,
            harborId: "cebu",
            difficulty: .beginner,
            durationMinutes: 4,
            weather: .clear,
            timeOfDay: .day,
            targetGoalCount: 5,
            unlockRank: .cadet,
            specialMechanic: .standard,
            xpReward: 100
        ),
        StoryMission(
            id: "rotterdam-fog-berths",
            title: "North Sea Fog Bank",
            storyHook: "Dense fog rolls across Rotterdam's Maasvlakte breakwaters. Guide seven commercial freighters and tankers into berth without a collision.",
            mode: .harborMaster,
            harborId: "rotterdam",
            difficulty: .intermediate,
            durationMinutes: 6,
            weather: .fog,
            timeOfDay: .day,
            targetGoalCount: 7,
            unlockRank: .lookout,
            specialMechanic: .standard,
            xpReward: 200
        ),
        StoryMission(
            id: "europoort-ais-audit",
            title: "Europoort Shard Triage",
            storyHook: "Heavy commercial radio chatter floods 162 MHz. Use your 14-shard ITU scanner and 3-mile filter to verify eight vessels.",
            mode: .commandCenter,
            harborId: "rotterdam",
            difficulty: .intermediate,
            durationMinutes: 6,
            weather: .clear,
            timeOfDay: .sunset,
            targetGoalCount: 8,
            unlockRank: .lookout,
            specialMechanic: .ghostShipInvestigation,
            xpReward: 210
        ),
        StoryMission(
            id: "antarctic-convoy",
            title: "Icebreaker Escort",
            storyHook: "Guide research ships and supply vessels past tabular icebergs to Rothera Wharf under polar snowfall.",
            mode: .harborMaster,
            harborId: "antarctica",
            difficulty: .intermediate,
            durationMinutes: 6,
            weather: .snow,
            timeOfDay: .day,
            targetGoalCount: 5,
            unlockRank: .navigator,
            specialMechanic: .standard,
            xpReward: 220
        ),
        StoryMission(
            id: "penguin-bay-explorer",
            title: "Under the Southern Lights",
            storyHook: "Explore Marguerite Bay at night, discover swimming penguins, whales, and the yellow deep-sea submarine.",
            mode: .explorer,
            harborId: "antarctica",
            difficulty: .beginner,
            durationMinutes: 5,
            weather: .snow,
            timeOfDay: .night,
            targetGoalCount: 5,
            unlockRank: .navigator,
            specialMechanic: .standard,
            xpReward: 150
        ),
        StoryMission(
            id: "adrift-in-ice",
            title: "Adrift Near B-19",
            storyHook: "A research vessel's rudder jammed near a giant tabular iceberg. Reach and tow three polar craft to safety.",
            mode: .coastGuard,
            harborId: "antarctica",
            difficulty: .intermediate,
            durationMinutes: 6,
            weather: .snow,
            timeOfDay: .sunset,
            targetGoalCount: 3,
            unlockRank: .navigator,
            specialMechanic: .perfectStormRescue,
            xpReward: 240
        ),
        StoryMission(
            id: "fjord-narrows-pilot",
            title: "Eagle Bend Narrows",
            storyHook: "Thread grand cruise liners and electric fjord ferries through Geiranger's steep cliffside passage.",
            mode: .harborMaster,
            harborId: "norway",
            difficulty: .intermediate,
            durationMinutes: 7,
            weather: .clear,
            timeOfDay: .sunset,
            targetGoalCount: 6,
            unlockRank: .rescueOfficer,
            specialMechanic: .standard,
            xpReward: 250
        ),
        StoryMission(
            id: "fjord-squall-rescue",
            title: "Squall Below Seven Sisters",
            storyHook: "Sudden mountain downdrafts disabled four small craft inside the fjord. Coordinate rapid rescues before they hit the skerry.",
            mode: .coastGuard,
            harborId: "norway",
            difficulty: .advanced,
            durationMinutes: 7,
            weather: .storm,
            timeOfDay: .day,
            targetGoalCount: 4,
            unlockRank: .rescueOfficer,
            specialMechanic: .perfectStormRescue,
            xpReward: 270
        ),
        StoryMission(
            id: "singapore-strait-mastery",
            title: "Strait of a Thousand Ships",
            storyHook: "Manage peak-hour container giants, LNG domes, and ferries converging on Singapore's four terminals.",
            mode: .harborMaster,
            harborId: "singapore",
            difficulty: .advanced,
            durationMinutes: 9,
            weather: .clear,
            timeOfDay: .night,
            targetGoalCount: 10,
            unlockRank: .harborMaster,
            specialMechanic: .giantContainerArrival,
            xpReward: 320
        ),
        StoryMission(
            id: "singapore-signal-storm",
            title: "Equatorial Lightning & Spoofed AIS",
            storyHook: "Tropical lightning corrupts VHF frames across Singapore Strait. Filter real vessels from multipath ghosts under time pressure.",
            mode: .commandCenter,
            harborId: "singapore",
            difficulty: .advanced,
            durationMinutes: 8,
            weather: .storm,
            timeOfDay: .night,
            targetGoalCount: 9,
            unlockRank: .commander,
            specialMechanic: .ghostShipInvestigation,
            xpReward: 350
        ),
        StoryMission(
            id: "hokulea-star-arrival",
            title: "Wayfinder's Homecoming",
            storyHook: "Welcome the double-hull Polynesian voyaging canoe home to Honolulu at sunset alongside escorting sailboats.",
            mode: .explorer,
            harborId: "honolulu",
            difficulty: .beginner,
            durationMinutes: 4,
            weather: .clear,
            timeOfDay: .sunset,
            targetGoalCount: 5,
            unlockRank: .cadet,
            specialMechanic: .standard,
            xpReward: 130
        ),
        StoryMission(
            id: "cebu-typhoon-watch",
            title: "Typhoon Shelter",
            storyHook: "Guide stranded outrigger ferries and fishing boats to safe harbor before the squall peaks.",
            mode: .coastGuard,
            harborId: "cebu",
            difficulty: .intermediate,
            durationMinutes: 6,
            weather: .storm,
            timeOfDay: .sunset,
            targetGoalCount: 4,
            unlockRank: .lookout,
            specialMechanic: .perfectStormRescue,
            xpReward: 210
        ),
        StoryMission(
            id: "admiral-gauntlet",
            title: "Admiral's Midnight Watch",
            storyHook: "The ultimate test: nighttime fog, giant container ships, and ghost radar contacts in Singapore Strait.",
            mode: .commandCenter,
            harborId: "singapore",
            difficulty: .advanced,
            durationMinutes: 10,
            weather: .fog,
            timeOfDay: .night,
            targetGoalCount: 12,
            unlockRank: .admiral,
            specialMechanic: .ghostShipInvestigation,
            xpReward: 500
        )
    ]

    public static func mission(forId id: String) -> StoryMission {
        all.first(where: { $0.id == id }) ?? all[0]
    }
}
