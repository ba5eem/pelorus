import Foundation

public enum CareerRank: Int, Codable, CaseIterable, Comparable, Sendable {
    case cadet = 0
    case lookout = 1
    case navigator = 2
    case rescueOfficer = 3
    case harborMaster = 4
    case commander = 5
    case admiral = 6

    public var title: String {
        switch self {
        case .cadet: return "Cadet"
        case .lookout: return "Lookout"
        case .navigator: return "Navigator"
        case .rescueOfficer: return "Rescue Officer"
        case .harborMaster: return "Harbor Master"
        case .commander: return "Commander"
        case .admiral: return "Admiral"
        }
    }

    public var summary: String {
        switch self {
        case .cadet: return "Learn to spot and identify vessels."
        case .lookout: return "Discover and track maritime traffic."
        case .navigator: return "Guide ships safely through channels."
        case .rescueOfficer: return "Coordinate coastal emergency rescues."
        case .harborMaster: return "Keep busy multi-berth harbors flowing."
        case .commander: return "Handle storms, traffic, and ghost signals."
        case .admiral: return "Master of every ocean environment."
        }
    }

    public var sfSymbol: String {
        switch self {
        case .cadet: return "star"
        case .lookout: return "binoculars.fill"
        case .navigator: return "safari.fill"
        case .rescueOfficer: return "lifepreserver.fill"
        case .harborMaster: return "anchor.circle.fill"
        case .commander: return "shield.checkered"
        case .admiral: return "crown.fill"
        }
    }

    public var requiredXP: Int {
        switch self {
        case .cadet: return 0
        case .lookout: return 150
        case .navigator: return 400
        case .rescueOfficer: return 800
        case .harborMaster: return 1_400
        case .commander: return 2_200
        case .admiral: return 3_200
        }
    }

    public static func < (lhs: CareerRank, rhs: CareerRank) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    public static func rank(forXP xp: Int) -> CareerRank {
        var result: CareerRank = .cadet
        for candidate in CareerRank.allCases where xp >= candidate.requiredXP {
            result = candidate
        }
        return result
    }
}

public struct IslandLandmass: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let center: HarborMeterPoint
    public let radiusMeters: Double
    public let elevationMeters: Double
    public let isIceberg: Bool

    public init(id: String, name: String, center: HarborMeterPoint, radiusMeters: Double, elevationMeters: Double, isIceberg: Bool = false) {
        self.id = id
        self.name = name
        self.center = center
        self.radiusMeters = radiusMeters
        self.elevationMeters = elevationMeters
        self.isIceberg = isIceberg
    }
}

public struct HarborDock: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let category: DockCategory
    public let position: HarborMeterPoint
    public let approachHeadingDegrees: Double

    public init(id: String, name: String, category: DockCategory, position: HarborMeterPoint, approachHeadingDegrees: Double) {
        self.id = id
        self.name = name
        self.category = category
        self.position = position
        self.approachHeadingDegrees = approachHeadingDegrees
    }
}

public struct LighthouseBeacon: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let position: HarborMeterPoint
    public let towerHeightMeters: Double
    public let sweepRPM: Double

    public init(id: String, name: String, position: HarborMeterPoint, towerHeightMeters: Double, sweepRPM: Double) {
        self.id = id
        self.name = name
        self.position = position
        self.towerHeightMeters = towerHeightMeters
        self.sweepRPM = sweepRPM
    }
}

public struct HarborEnvironment: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let regionSubtitle: String
    public let unlockRank: CareerRank
    public let originCoordinate: GeoCoordinate
    public let deepWaterColor: RGBColorTriplet
    public let shallowLagoonColor: RGBColorTriplet
    public let terrainPrimaryColor: RGBColorTriplet
    public let terrainAccentColor: RGBColorTriplet
    public let islands: [IslandLandmass]
    public let docks: [HarborDock]
    public let lighthouses: [LighthouseBeacon]
    public let spawnGates: [HarborMeterPoint]
    public let shipwreckSpot: HarborMeterPoint
}

/// Six stylized, handcrafted maritime worlds spanning tropical reefs, industrial ports, polar ice, and narrow fjords.
public enum HarborWorldCatalog {
    public static let all: [HarborEnvironment] = [
        // 1. HONOLULU — Training & Harbor Operations (Unlocked at Cadet)
        HarborEnvironment(
            id: "honolulu",
            name: "Honolulu",
            regionSubtitle: "Oʻahu · Training & Harbor Operations",
            unlockRank: .cadet,
            originCoordinate: GeoCoordinate(lat: 21.3038, lon: -157.8784),
            deepWaterColor: RGBColorTriplet(0.05, 0.28, 0.44),
            shallowLagoonColor: RGBColorTriplet(0.14, 0.62, 0.68),
            terrainPrimaryColor: RGBColorTriplet(0.32, 0.56, 0.34),
            terrainAccentColor: RGBColorTriplet(0.86, 0.78, 0.58),
            islands: [
                IslandLandmass(id: "sand-island", name: "Sand Island", center: HarborMeterPoint(x: -165, z: -115), radiusMeters: 74, elevationMeters: 18),
                IslandLandmass(id: "magic-reef", name: "Ala Moana Headland", center: HarborMeterPoint(x: 185, z: -125), radiusMeters: 86, elevationMeters: 34),
                IslandLandmass(id: "coral-shoal", name: "Mamala Coral Islet", center: HarborMeterPoint(x: -195, z: 135), radiusMeters: 42, elevationMeters: 11)
            ],
            docks: [
                HarborDock(id: "hnl-cargo", name: "Sand Island Pier 51", category: .cargo, position: HarborMeterPoint(x: -95, z: -92), approachHeadingDegrees: 325),
                HarborDock(id: "hnl-ferry", name: "Aloha Passenger Quay", category: .passenger, position: HarborMeterPoint(x: 102, z: -98), approachHeadingDegrees: 35),
                HarborDock(id: "hnl-rescue", name: "Coast Guard Base Honolulu", category: .service, position: HarborMeterPoint(x: -12, z: -145), approachHeadingDegrees: 0),
                HarborDock(id: "hnl-research", name: "Kewalo Marine Lab Slip", category: .research, position: HarborMeterPoint(x: 148, z: -55), approachHeadingDegrees: 65)
            ],
            lighthouses: [
                LighthouseBeacon(id: "aloha-tower", name: "Aloha Harbor Beacon", position: HarborMeterPoint(x: -108, z: -65), towerHeightMeters: 28, sweepRPM: 8.0)
            ],
            spawnGates: [
                HarborMeterPoint(x: -180, z: 240),
                HarborMeterPoint(x: -45, z: 255),
                HarborMeterPoint(x: 90, z: 245),
                HarborMeterPoint(x: 215, z: 190)
            ],
            shipwreckSpot: HarborMeterPoint(x: -145, z: 118)
        ),

        // 2. CEBU — Island Hopping & Ferry Traffic (Unlocked at Cadet)
        HarborEnvironment(
            id: "cebu",
            name: "Cebu",
            regionSubtitle: "Philippines · Island Hopping & Sanctuary Reefs",
            unlockRank: .cadet,
            originCoordinate: GeoCoordinate(lat: 10.2926, lon: 123.9022),
            deepWaterColor: RGBColorTriplet(0.06, 0.36, 0.50),
            shallowLagoonColor: RGBColorTriplet(0.18, 0.74, 0.70),
            terrainPrimaryColor: RGBColorTriplet(0.26, 0.60, 0.36),
            terrainAccentColor: RGBColorTriplet(0.92, 0.86, 0.68),
            islands: [
                IslandLandmass(id: "mactan", name: "Mactan Point", center: HarborMeterPoint(x: 165, z: -95), radiusMeters: 78, elevationMeters: 22),
                IslandLandmass(id: "nalusuan", name: "Nalusuan Sanctuary", center: HarborMeterPoint(x: -140, z: -45), radiusMeters: 52, elevationMeters: 16),
                IslandLandmass(id: "olango", name: "Olango Atoll", center: HarborMeterPoint(x: 45, z: 110), radiusMeters: 46, elevationMeters: 14),
                IslandLandmass(id: "hilutungan", name: "Karst Outcrop", center: HarborMeterPoint(x: -175, z: 145), radiusMeters: 38, elevationMeters: 28)
            ],
            docks: [
                HarborDock(id: "ceb-ferry-a", name: "Pier 1 Fast Ferry", category: .passenger, position: HarborMeterPoint(x: -82, z: -42), approachHeadingDegrees: 290),
                HarborDock(id: "ceb-cargo", name: "Cebu International Port", category: .cargo, position: HarborMeterPoint(x: 92, z: -95), approachHeadingDegrees: 25),
                HarborDock(id: "ceb-research", name: "Sanctuary Reef Pier", category: .research, position: HarborMeterPoint(x: 8, z: 68), approachHeadingDegrees: 180),
                HarborDock(id: "ceb-service", name: "Mactan Rescue Slip", category: .service, position: HarborMeterPoint(x: 125, z: -32), approachHeadingDegrees: 80)
            ],
            lighthouses: [
                LighthouseBeacon(id: "lauis-ledge", name: "Lauis Ledge Light", position: HarborMeterPoint(x: -98, z: -12), towerHeightMeters: 24, sweepRPM: 10.0)
            ],
            spawnGates: [
                HarborMeterPoint(x: -235, z: 40),
                HarborMeterPoint(x: -110, z: 245),
                HarborMeterPoint(x: 135, z: 240),
                HarborMeterPoint(x: 245, z: 75)
            ],
            shipwreckSpot: HarborMeterPoint(x: -128, z: 125)
        ),

        // 3. ROTTERDAM — Complex Commercial Shipping (Unlocked at Lookout)
        HarborEnvironment(
            id: "rotterdam",
            name: "Rotterdam",
            regionSubtitle: "Netherlands · Maasvlakte Megaport",
            unlockRank: .lookout,
            originCoordinate: GeoCoordinate(lat: 51.9545, lon: 4.1328),
            deepWaterColor: RGBColorTriplet(0.08, 0.22, 0.34),
            shallowLagoonColor: RGBColorTriplet(0.16, 0.38, 0.48),
            terrainPrimaryColor: RGBColorTriplet(0.38, 0.44, 0.42),
            terrainAccentColor: RGBColorTriplet(0.76, 0.72, 0.62),
            islands: [
                IslandLandmass(id: "maasvlakte-n", name: "North Breakwater", center: HarborMeterPoint(x: -175, z: -125), radiusMeters: 85, elevationMeters: 14),
                IslandLandmass(id: "europoort-s", name: "Europoort Quay", center: HarborMeterPoint(x: 170, z: -110), radiusMeters: 92, elevationMeters: 16),
                IslandLandmass(id: "dyke-spit", name: "Hoek Sea Wall", center: HarborMeterPoint(x: 195, z: 85), radiusMeters: 48, elevationMeters: 12)
            ],
            docks: [
                HarborDock(id: "rtm-cargo-1", name: "Delta Container Berth", category: .cargo, position: HarborMeterPoint(x: -95, z: -102), approachHeadingDegrees: 330),
                HarborDock(id: "rtm-cargo-2", name: "Euromax Deep Quay", category: .cargo, position: HarborMeterPoint(x: 84, z: -108), approachHeadingDegrees: 20),
                HarborDock(id: "rtm-service", name: "Kotug Tug Basin", category: .service, position: HarborMeterPoint(x: 2, z: -150), approachHeadingDegrees: 0),
                HarborDock(id: "rtm-passenger", name: "Hook Ferry Terminal", category: .passenger, position: HarborMeterPoint(x: 145, z: 42), approachHeadingDegrees: 90)
            ],
            lighthouses: [
                LighthouseBeacon(id: "hoek-light", name: "Hoek van Holland Light", position: HarborMeterPoint(x: -112, z: -55), towerHeightMeters: 30, sweepRPM: 9.0)
            ],
            spawnGates: [
                HarborMeterPoint(x: -220, z: 220),
                HarborMeterPoint(x: -70, z: 255),
                HarborMeterPoint(x: 65, z: 255),
                HarborMeterPoint(x: -235, z: 75)
            ],
            shipwreckSpot: HarborMeterPoint(x: 138, z: 145)
        ),

        // 4. ANTARCTICA — Ice Navigation & Exploration (Unlocked at Navigator)
        HarborEnvironment(
            id: "antarctica",
            name: "Antarctica",
            regionSubtitle: "Marguerite Bay · Glaciers & Icebreakers",
            unlockRank: .navigator,
            originCoordinate: GeoCoordinate(lat: -67.5670, lon: -68.1260),
            deepWaterColor: RGBColorTriplet(0.04, 0.16, 0.30),
            shallowLagoonColor: RGBColorTriplet(0.24, 0.56, 0.74),
            terrainPrimaryColor: RGBColorTriplet(0.88, 0.94, 0.98),
            terrainAccentColor: RGBColorTriplet(0.62, 0.80, 0.92),
            islands: [
                IslandLandmass(id: "glacier-shelf", name: "Rothera Ice Shelf", center: HarborMeterPoint(x: -155, z: -130), radiusMeters: 86, elevationMeters: 32, isIceberg: true),
                IslandLandmass(id: "tabular-berg-a", name: "Tabular Iceberg B-19", center: HarborMeterPoint(x: 155, z: -65), radiusMeters: 64, elevationMeters: 28, isIceberg: true),
                IslandLandmass(id: "sea-stack-ice", name: "Blue Ice Spire", center: HarborMeterPoint(x: -65, z: 75), radiusMeters: 38, elevationMeters: 24, isIceberg: true)
            ],
            docks: [
                HarborDock(id: "ant-research", name: "Polar Station Wharf", category: .research, position: HarborMeterPoint(x: -82, z: -102), approachHeadingDegrees: 335),
                HarborDock(id: "ant-service", name: "Icebreaker Mooring", category: .service, position: HarborMeterPoint(x: 88, z: -78), approachHeadingDegrees: 35),
                HarborDock(id: "ant-cargo", name: "Supply Ice Pier", category: .cargo, position: HarborMeterPoint(x: -12, z: -150), approachHeadingDegrees: 0),
                HarborDock(id: "ant-passenger", name: "Expedition Zodiac Landing", category: .passenger, position: HarborMeterPoint(x: 122, z: -15), approachHeadingDegrees: 75)
            ],
            lighthouses: [
                LighthouseBeacon(id: "polar-beacon", name: "Aurora Station Beacon", position: HarborMeterPoint(x: -88, z: -68), towerHeightMeters: 22, sweepRPM: 7.0)
            ],
            spawnGates: [
                HarborMeterPoint(x: -210, z: 230),
                HarborMeterPoint(x: 20, z: 250),
                HarborMeterPoint(x: 185, z: 215),
                HarborMeterPoint(x: 240, z: 85)
            ],
            shipwreckSpot: HarborMeterPoint(x: -142, z: 98)
        ),

        // 5. NORWAY — Narrow Passage Navigation (Unlocked at Rescue Officer)
        HarborEnvironment(
            id: "norway",
            name: "Norway",
            regionSubtitle: "Geirangerfjord · Steep Cliffs & Winding Narrows",
            unlockRank: .rescueOfficer,
            originCoordinate: GeoCoordinate(lat: 62.1015, lon: 7.2059),
            deepWaterColor: RGBColorTriplet(0.05, 0.22, 0.28),
            shallowLagoonColor: RGBColorTriplet(0.12, 0.44, 0.46),
            terrainPrimaryColor: RGBColorTriplet(0.20, 0.42, 0.28),
            terrainAccentColor: RGBColorTriplet(0.52, 0.56, 0.58),
            islands: [
                IslandLandmass(id: "west-wall", name: "Seven Sisters Cliff", center: HarborMeterPoint(x: -175, z: -20), radiusMeters: 92, elevationMeters: 52),
                IslandLandmass(id: "east-wall", name: "Eagle Bend Headland", center: HarborMeterPoint(x: 175, z: -55), radiusMeters: 90, elevationMeters: 48),
                IslandLandmass(id: "fjord-skerry", name: "Mid-Channel Skerry", center: HarborMeterPoint(x: 28, z: 82), radiusMeters: 34, elevationMeters: 16)
            ],
            docks: [
                HarborDock(id: "nor-passenger", name: "Geiranger Cruise Quay", category: .passenger, position: HarborMeterPoint(x: -55, z: -145), approachHeadingDegrees: 350),
                HarborDock(id: "nor-service", name: "Redningsselskapet Slip", category: .service, position: HarborMeterPoint(x: 52, z: -145), approachHeadingDegrees: 10),
                HarborDock(id: "nor-cargo", name: "Timber & Fish Wharf", category: .cargo, position: HarborMeterPoint(x: -88, z: -55), approachHeadingDegrees: 300),
                HarborDock(id: "nor-research", name: "Fjord Hydrography Pier", category: .research, position: HarborMeterPoint(x: 88, z: -72), approachHeadingDegrees: 55)
            ],
            lighthouses: [
                LighthouseBeacon(id: "skerry-light", name: "Fjord Narrows Sector Light", position: HarborMeterPoint(x: 28, z: 62), towerHeightMeters: 20, sweepRPM: 11.0)
            ],
            spawnGates: [
                HarborMeterPoint(x: -65, z: 255),
                HarborMeterPoint(x: 95, z: 250),
                HarborMeterPoint(x: -115, z: 235)
            ],
            shipwreckSpot: HarborMeterPoint(x: 98, z: 125)
        ),

        // 6. SINGAPORE — Extreme Traffic Management (Unlocked at Harbor Master)
        HarborEnvironment(
            id: "singapore",
            name: "Singapore",
            regionSubtitle: "Singapore Strait · Extreme Commercial Density",
            unlockRank: .harborMaster,
            originCoordinate: GeoCoordinate(lat: 1.2644, lon: 103.8220),
            deepWaterColor: RGBColorTriplet(0.06, 0.25, 0.36),
            shallowLagoonColor: RGBColorTriplet(0.15, 0.50, 0.56),
            terrainPrimaryColor: RGBColorTriplet(0.28, 0.50, 0.38),
            terrainAccentColor: RGBColorTriplet(0.84, 0.82, 0.76),
            islands: [
                IslandLandmass(id: "tuas-finger", name: "Tuas Mega Pier", center: HarborMeterPoint(x: -170, z: -115), radiusMeters: 84, elevationMeters: 24),
                IslandLandmass(id: "sentosa-ridge", name: "Sentosa Ridge", center: HarborMeterPoint(x: 155, z: -120), radiusMeters: 82, elevationMeters: 26),
                IslandLandmass(id: "bukom-isle", name: "Bukom Refinery Isle", center: HarborMeterPoint(x: -145, z: 85), radiusMeters: 46, elevationMeters: 18),
                IslandLandmass(id: "st-johns", name: "Sisters Reef", center: HarborMeterPoint(x: 165, z: 95), radiusMeters: 42, elevationMeters: 15)
            ],
            docks: [
                HarborDock(id: "sgp-cargo-w", name: "Pasir Panjang Berth A", category: .cargo, position: HarborMeterPoint(x: -95, z: -98), approachHeadingDegrees: 335),
                HarborDock(id: "sgp-cargo-e", name: "Brani Megamax Terminal", category: .cargo, position: HarborMeterPoint(x: 78, z: -108), approachHeadingDegrees: 20),
                HarborDock(id: "sgp-passenger", name: "Marina Bay Cruise Center", category: .passenger, position: HarborMeterPoint(x: 122, z: -48), approachHeadingDegrees: 65),
                HarborDock(id: "sgp-service", name: "MPA Patrol & Tug Base", category: .service, position: HarborMeterPoint(x: -6, z: -152), approachHeadingDegrees: 0)
            ],
            lighthouses: [
                LighthouseBeacon(id: "raffles-light", name: "Raffles Strait Light", position: HarborMeterPoint(x: 145, z: 72), towerHeightMeters: 29, sweepRPM: 12.0)
            ],
            spawnGates: [
                HarborMeterPoint(x: -235, z: 210),
                HarborMeterPoint(x: -75, z: 255),
                HarborMeterPoint(x: 75, z: 255),
                HarborMeterPoint(x: 235, z: 210),
                HarborMeterPoint(x: 0, z: 260)
            ],
            shipwreckSpot: HarborMeterPoint(x: -65, z: 148)
        )
    ]

    public static func harbor(forId id: String) -> HarborEnvironment {
        all.first(where: { $0.id == id }) ?? all[0]
    }
}
