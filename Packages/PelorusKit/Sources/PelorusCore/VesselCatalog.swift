import Foundation

public enum VesselRarity: String, Codable, CaseIterable, Sendable {
    case common = "Common"
    case rare = "Rare"
    case legendary = "Legendary"
    case mystery = "Mystery"

    public var sortOrder: Int {
        switch self {
        case .common: return 0
        case .rare: return 1
        case .legendary: return 2
        case .mystery: return 3
        }
    }
}

public enum DockCategory: String, Codable, CaseIterable, Sendable {
    case cargo = "Cargo Pier"
    case passenger = "Passenger Quay"
    case service = "Rescue & Tug Slip"
    case research = "Expedition Berth"

    public var sfSymbol: String {
        switch self {
        case .cargo: return "shippingbox.fill"
        case .passenger: return "person.2.fill"
        case .service: return "lifepreserver.fill"
        case .research: return "safari.fill"
        }
    }
}

public enum ProceduralHullArchetype: String, Codable, CaseIterable, Sendable {
    case tugboat
    case containerShip
    case ultraContainer
    case ferry
    case cruiseShip
    case fishingBoat
    case sailboat
    case coastGuardCutter
    case tanker
    case icebreaker
    case researchVessel
    case submarine
    case aircraftCarrier
    case voyagingCanoe
    case ghostSchooner
    case shipwreck
}

public struct RGBColorTriplet: Codable, Equatable, Sendable {
    public let r: Double
    public let g: Double
    public let b: Double

    public init(_ r: Double, _ g: Double, _ b: Double) {
        self.r = r
        self.g = g
        self.b = b
    }
}

public struct VesselSpec: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let rarity: VesselRarity
    public let archetype: ProceduralHullArchetype
    public let preferredDock: DockCategory
    public let sfSymbol: String
    public let lengthMeters: Double
    public let beamMeters: Double
    public let maxSpeedKnots: Double
    public let hornFundamentalHz: Double
    public let sampleMidPrefix: String
    public let hullColor: RGBColorTriplet
    public let accentColor: RGBColorTriplet
    public let kidSummary: String
    public let engineeringNotes: String
}

/// Complete 30-vessel Maritime Encyclopedia (12 Common, 9 Rare, 6 Legendary, 3 Mystery).
public enum VesselCatalog {
    public static let all: [VesselSpec] = [
        // MARK: - 12 COMMON VESSELS
        VesselSpec(
            id: "harbor-tug",
            name: "Harbor Tugboat",
            rarity: .common,
            archetype: .tugboat,
            preferredDock: .service,
            sfSymbol: "ferry.fill",
            lengthMeters: 32,
            beamMeters: 11,
            maxSpeedKnots: 13.5,
            hornFundamentalHz: 220,
            sampleMidPrefix: "367",
            hullColor: RGBColorTriplet(0.86, 0.34, 0.23),
            accentColor: RGBColorTriplet(0.95, 0.93, 0.88),
            kidSummary: "Small but mighty! Tugboats push and pull ships ten times bigger than themselves safely into dock.",
            engineeringNotes: "Azimuth stern-drive tractor tug generating 65+ tonnes of bollard pull; broadcasts high-rate Class A AIS updates during harbor assists."
        ),
        VesselSpec(
            id: "feedermax-container",
            name: "FeederMax Container Ship",
            rarity: .common,
            archetype: .containerShip,
            preferredDock: .cargo,
            sfSymbol: "shippingbox.fill",
            lengthMeters: 172,
            beamMeters: 28,
            maxSpeedKnots: 18.5,
            hornFundamentalHz: 110,
            sampleMidPrefix: "538",
            hullColor: RGBColorTriplet(0.16, 0.34, 0.52),
            accentColor: RGBColorTriplet(0.86, 0.55, 0.22),
            kidSummary: "Stacked with colorful steel boxes carrying bicycles, fruit, and toys between island ports.",
            engineeringNotes: "1,800 TEU regional container feeder; transmits ITU-R M.1371 Type 1 position frames every 6–10 seconds."
        ),
        VesselSpec(
            id: "island-ferry",
            name: "Inter-Island Fast Ferry",
            rarity: .common,
            archetype: .ferry,
            preferredDock: .passenger,
            sfSymbol: "person.3.fill",
            lengthMeters: 88,
            beamMeters: 21,
            maxSpeedKnots: 28.0,
            hornFundamentalHz: 185,
            sampleMidPrefix: "548",
            hullColor: RGBColorTriplet(0.94, 0.95, 0.96),
            accentColor: RGBColorTriplet(0.18, 0.62, 0.78),
            kidSummary: "Skims across turquoise channels carrying families, commuters, and scooters from island to island.",
            engineeringNotes: "Twin-waterjet aluminum catamaran hull; above 23 knots Class A AIS reporting interval automatically tightens to 2 seconds."
        ),
        VesselSpec(
            id: "coastal-trawler",
            name: "Coastal Fishing Boat",
            rarity: .common,
            archetype: .fishingBoat,
            preferredDock: .service,
            sfSymbol: "fish.fill",
            lengthMeters: 26,
            beamMeters: 7.5,
            maxSpeedKnots: 11.0,
            hornFundamentalHz: 247,
            sampleMidPrefix: "368",
            hullColor: RGBColorTriplet(0.22, 0.54, 0.48),
            accentColor: RGBColorTriplet(0.92, 0.72, 0.28),
            kidSummary: "Heads out before sunrise with seagulls following right behind its nets.",
            engineeringNotes: "Broadcasts AIS Navigational Status 7 ('Engaged in fishing'), signaling right-of-way priority in coastal lanes."
        ),
        VesselSpec(
            id: "sailing-catamaran",
            name: "Tradewind Catamaran",
            rarity: .common,
            archetype: .sailboat,
            preferredDock: .passenger,
            sfSymbol: "sailboat.fill",
            lengthMeters: 22,
            beamMeters: 10,
            maxSpeedKnots: 12.5,
            hornFundamentalHz: 294,
            sampleMidPrefix: "368",
            hullColor: RGBColorTriplet(0.96, 0.95, 0.91),
            accentColor: RGBColorTriplet(0.88, 0.44, 0.30),
            kidSummary: "Twin hulls and tall sails let it glide quietly right past dolphins without waking them.",
            engineeringNotes: "Uses low-power 2W CSTDMA Class B AIS (Message Type 18) with Nav Status 8 ('Under way sailing')."
        ),
        VesselSpec(
            id: "pilot-launch",
            name: "Harbor Pilot Launch",
            rarity: .common,
            archetype: .coastGuardCutter,
            preferredDock: .service,
            sfSymbol: "bolt.horizontal.fill",
            lengthMeters: 19,
            beamMeters: 5.6,
            maxSpeedKnots: 25.0,
            hornFundamentalHz: 277,
            sampleMidPrefix: "366",
            hullColor: RGBColorTriplet(0.95, 0.72, 0.18),
            accentColor: RGBColorTriplet(0.12, 0.18, 0.26),
            kidSummary: "Races out to meet giant ships so a local captain can climb a rope ladder and guide them home.",
            engineeringNotes: "Deep-V planing hull built with heavy rubber fendering for alongside pilot transfers in rough harbor swells."
        ),
        VesselSpec(
            id: "product-tanker",
            name: "Coastal Fuel Tanker",
            rarity: .common,
            archetype: .tanker,
            preferredDock: .cargo,
            sfSymbol: "drop.fill",
            lengthMeters: 145,
            beamMeters: 23,
            maxSpeedKnots: 14.5,
            hornFundamentalHz: 116,
            sampleMidPrefix: "636",
            hullColor: RGBColorTriplet(0.48, 0.18, 0.20),
            accentColor: RGBColorTriplet(0.92, 0.92, 0.92),
            kidSummary: "A long, steady ship with pipes along its deck that delivers fuel to island power plants.",
            engineeringNotes: "Double-hull tanker requiring extended stopping distances and tugboat escort inside restricted channels."
        ),
        VesselSpec(
            id: "buoy-tender",
            name: "Lighthouse & Buoy Tender",
            rarity: .common,
            archetype: .researchVessel,
            preferredDock: .service,
            sfSymbol: "light.beacon.max.fill",
            lengthMeters: 54,
            beamMeters: 13,
            maxSpeedKnots: 13.0,
            hornFundamentalHz: 165,
            sampleMidPrefix: "366",
            hullColor: RGBColorTriplet(0.14, 0.18, 0.22),
            accentColor: RGBColorTriplet(0.88, 0.35, 0.25),
            kidSummary: "Uses its big deck crane to keep blinking green and red channel buoys shining bright.",
            engineeringNotes: "Equipped with Dynamic Positioning (DP-1) to hold meter-level station while servicing Aids to Navigation (`993xxxxxx` MMSIs)."
        ),
        VesselSpec(
            id: "water-taxi",
            name: "Fjord Water Bus",
            rarity: .common,
            archetype: .ferry,
            preferredDock: .passenger,
            sfSymbol: "tram.fill",
            lengthMeters: 34,
            beamMeters: 9,
            maxSpeedKnots: 22.0,
            hornFundamentalHz: 262,
            sampleMidPrefix: "257",
            hullColor: RGBColorTriplet(0.18, 0.46, 0.68),
            accentColor: RGBColorTriplet(0.96, 0.82, 0.32),
            kidSummary: "Like a quiet electric school bus on water, hopping between cliffside villages.",
            engineeringNotes: "Battery-electric composite catamaran operating zero-emission commuter routes in Norwegian fjords."
        ),
        VesselSpec(
            id: "barge-pusher",
            name: "articulated Cargo Barge",
            rarity: .common,
            archetype: .cargoShipAlias,
            preferredDock: .cargo,
            sfSymbol: "square.stack.3d.down.right.fill",
            lengthMeters: 118,
            beamMeters: 22,
            maxSpeedKnots: 10.5,
            hornFundamentalHz: 130,
            sampleMidPrefix: "244",
            hullColor: RGBColorTriplet(0.28, 0.34, 0.40),
            accentColor: RGBColorTriplet(0.78, 0.48, 0.22),
            kidSummary: "A flat floating platform stacked with lumber, cranes, and island supplies.",
            engineeringNotes: "Articulated Tug-Barge (ATB) pinned mechanically at the stern notch for inter-island freight."
        ),
        VesselSpec(
            id: "day-schooner",
            name: "Wooden Gaff Schooner",
            rarity: .common,
            archetype: .sailboat,
            preferredDock: .passenger,
            sfSymbol: "wind",
            lengthMeters: 36,
            beamMeters: 8,
            maxSpeedKnots: 10.0,
            hornFundamentalHz: 233,
            sampleMidPrefix: "227",
            hullColor: RGBColorTriplet(0.42, 0.26, 0.16),
            accentColor: RGBColorTriplet(0.95, 0.91, 0.82),
            kidSummary: "A classic two-masted wooden sailboat catching the afternoon breeze.",
            engineeringNotes: "Traditional timber hull retrofitted with masthead VHF AIS antenna for modern harbor visibility."
        ),
        VesselSpec(
            id: "harbor-fireboat",
            name: "Firefighting Rescue Boat",
            rarity: .common,
            archetype: .tugboat,
            preferredDock: .service,
            sfSymbol: "flame.fill",
            lengthMeters: 29,
            beamMeters: 9,
            maxSpeedKnots: 19.5,
            hornFundamentalHz: 208,
            sampleMidPrefix: "367",
            hullColor: RGBColorTriplet(0.88, 0.20, 0.20),
            accentColor: RGBColorTriplet(0.96, 0.96, 0.96),
            kidSummary: "Sprays giant rainbows of seawater from water cannons to put out fires and celebrate big arrivals!",
            engineeringNotes: "Pumps over 40,000 liters/minute via turbine-driven monitors while counter-thrusting against nozzle recoil."
        ),

        // MARK: - 9 RARE VESSELS
        VesselSpec(
            id: "coast-guard-cutter",
            name: "Fast Response Cutter",
            rarity: .rare,
            archetype: .coastGuardCutter,
            preferredDock: .service,
            sfSymbol: "cross.case.fill",
            lengthMeters: 47,
            beamMeters: 8.5,
            maxSpeedKnots: 28.0,
            hornFundamentalHz: 196,
            sampleMidPrefix: "366",
            hullColor: RGBColorTriplet(0.96, 0.96, 0.97),
            accentColor: RGBColorTriplet(0.90, 0.32, 0.16),
            kidSummary: "Braves crashing waves and dark storms with its bright orange racing stripe to bring sailors safely home.",
            engineeringNotes: "Sentinel-class patrol cutter with stern-launch rescue boat ramp and directional VHF DF search array."
        ),
        VesselSpec(
            id: "ocean-cruise-liner",
            name: "Grand Ocean Cruise Ship",
            rarity: .rare,
            archetype: .cruiseShip,
            preferredDock: .passenger,
            sfSymbol: "sparkles",
            lengthMeters: 294,
            beamMeters: 36,
            maxSpeedKnots: 21.5,
            hornFundamentalHz: 92,
            sampleMidPrefix: "351",
            hullColor: RGBColorTriplet(0.97, 0.97, 0.98),
            accentColor: RGBColorTriplet(0.16, 0.44, 0.76),
            kidSummary: "A floating neighborhood with swimming pools, balconies, and a booming musical horn!",
            engineeringNotes: "Diesel-electric azipod propulsion + bow thrusters enable crabbing sideways onto passenger quays without tugs in calm wind."
        ),
        VesselSpec(
            id: "polar-research-ship",
            name: "Polar Research Vessel",
            rarity: .rare,
            archetype: .researchVessel,
            preferredDock: .research,
            sfSymbol: "globe.americas.fill",
            lengthMeters: 118,
            beamMeters: 22,
            maxSpeedKnots: 15.5,
            hornFundamentalHz: 123,
            sampleMidPrefix: "211",
            hullColor: RGBColorTriplet(0.14, 0.36, 0.62),
            accentColor: RGBColorTriplet(0.92, 0.93, 0.95),
            kidSummary: "Carries ocean scientists, weather balloons, and underwater cameras to study whales and glaciers.",
            engineeringNotes: "Inspired by RV Polarstern; acoustically quieted hull prevents sonar interference during bathymetric mapping."
        ),
        VesselSpec(
            id: "heavy-icebreaker",
            name: "Arctic Heavy Icebreaker",
            rarity: .rare,
            archetype: .icebreaker,
            preferredDock: .research,
            sfSymbol: "snowflake",
            lengthMeters: 134,
            beamMeters: 28,
            maxSpeedKnots: 16.0,
            hornFundamentalHz: 98,
            sampleMidPrefix: "316",
            hullColor: RGBColorTriplet(0.84, 0.24, 0.18),
            accentColor: RGBColorTriplet(0.96, 0.86, 0.65),
            kidSummary: "Slides its rounded spoon-shaped bow right on top of thick sea ice to crack a safe path for other ships.",
            engineeringNotes: "Reinforced Polar Class 2 steel plating with hull air-bubbler lubrication system to reduce ice friction."
        ),
        VesselSpec(
            id: "lng-spherical-carrier",
            name: "Moss-Dome LNG Carrier",
            rarity: .rare,
            archetype: .tanker,
            preferredDock: .cargo,
            sfSymbol: "circle.grid.2x2.fill",
            lengthMeters: 288,
            beamMeters: 46,
            maxSpeedKnots: 19.0,
            hornFundamentalHz: 87,
            sampleMidPrefix: "431",
            hullColor: RGBColorTriplet(0.18, 0.56, 0.54),
            accentColor: RGBColorTriplet(0.93, 0.38, 0.28),
            kidSummary: "Easy to spot from miles away thanks to the four giant round domes lined up along its deck!",
            engineeringNotes: "Cryogenic spherical aluminum tanks hold liquefied natural gas at -162°C; carries AIS hazardous cargo indicator."
        ),
        VesselSpec(
            id: "cable-layer",
            name: "Subsea Fiber Cable Ship",
            rarity: .rare,
            archetype: .researchVessel,
            preferredDock: .research,
            sfSymbol: "network",
            lengthMeters: 140,
            beamMeters: 24,
            maxSpeedKnots: 14.0,
            hornFundamentalHz: 110,
            sampleMidPrefix: "235",
            hullColor: RGBColorTriplet(0.20, 0.26, 0.44),
            accentColor: RGBColorTriplet(0.95, 0.56, 0.18),
            kidSummary: "Unspools thousands of miles of glass cable across the ocean floor to connect islands and continents.",
            engineeringNotes: "Broadcasts AIS Nav Status 2 ('Restricted in ability to maneuver') while paying out armored optical cable."
        ),
        VesselSpec(
            id: "heavy-lift-semi",
            name: "Semi-Submersible Heavy Lift",
            rarity: .rare,
            archetype: .cargoShipAlias,
            preferredDock: .cargo,
            sfSymbol: "arrow.up.and.down.square.fill",
            lengthMeters: 216,
            beamMeters: 43,
            maxSpeedKnots: 13.0,
            hornFundamentalHz: 82,
            sampleMidPrefix: "244",
            hullColor: RGBColorTriplet(0.88, 0.52, 0.16),
            accentColor: RGBColorTriplet(0.15, 0.22, 0.30),
            kidSummary: "A ship that carries OTHER ships! It sinks its middle deck underwater and floats whole boats onto its back.",
            engineeringNotes: "Ballasts main deck 10 meters below the waterline to float-on damaged vessels or offshore platforms."
        ),
        VesselSpec(
            id: "tall-ship-barque",
            name: "Three-Masted Training Barque",
            rarity: .rare,
            archetype: .sailboat,
            preferredDock: .passenger,
            sfSymbol: "flag.fill",
            lengthMeters: 89,
            beamMeters: 12,
            maxSpeedKnots: 14.0,
            hornFundamentalHz: 174,
            sampleMidPrefix: "257",
            hullColor: RGBColorTriplet(0.96, 0.95, 0.92),
            accentColor: RGBColorTriplet(0.76, 0.58, 0.24),
            kidSummary: "Towering square sails and brass bells—cadets climb high into the rigging to unfurl the canvas.",
            engineeringNotes: "Square-rigged sail training ship carrying over 2,000 m² of canvas alongside modern radar and AIS transponders."
        ),
        VesselSpec(
            id: "high-speed-hydrofoil",
            name: "Winged Passenger Hydrofoil",
            rarity: .rare,
            archetype: .ferry,
            preferredDock: .passenger,
            sfSymbol: "hare.fill",
            lengthMeters: 35,
            beamMeters: 10,
            maxSpeedKnots: 38.0,
            hornFundamentalHz: 311,
            sampleMidPrefix: "431",
            hullColor: RGBColorTriplet(0.14, 0.62, 0.86),
            accentColor: RGBColorTriplet(0.97, 0.97, 0.97),
            kidSummary: "Rises up on underwater wings and flies above the waves like a seabird!",
            engineeringNotes: "Submerged computer-stabilized foils lift the hull clear of wave drag above 18 knots."
        ),

        // MARK: - 6 LEGENDARY VESSELS
        VesselSpec(
            id: "ultra-container-giant",
            name: "Ultra-Large Container Giant",
            rarity: .legendary,
            archetype: .ultraContainer,
            preferredDock: .cargo,
            sfSymbol: "crown.fill",
            lengthMeters: 399,
            beamMeters: 61,
            maxSpeedKnots: 20.0,
            hornFundamentalHz: 65,
            sampleMidPrefix: "563",
            hullColor: RGBColorTriplet(0.14, 0.48, 0.66),
            accentColor: RGBColorTriplet(0.88, 0.34, 0.24),
            kidSummary: "Longer than four football fields! The entire harbor clears the channel and tugs escort it in.",
            engineeringNotes: "24,000 TEU Megamax hull; twin-island bridge design improves forward line-of-sight over 12-high container stacks."
        ),
        VesselSpec(
            id: "research-submarine",
            name: "Deep-Ocean Research Sub",
            rarity: .legendary,
            archetype: .submarine,
            preferredDock: .research,
            sfSymbol: "eye.circle.fill",
            lengthMeters: 42,
            beamMeters: 8,
            maxSpeedKnots: 16.0,
            hornFundamentalHz: 146,
            sampleMidPrefix: "227",
            hullColor: RGBColorTriplet(0.95, 0.76, 0.16),
            accentColor: RGBColorTriplet(0.16, 0.22, 0.28),
            kidSummary: "A bright yellow submarine with round glass viewports built to explore glowing creatures in the deep sea.",
            engineeringNotes: "Titanium pressure hull; transmits VHF AIS only while surfaced—disappears from 162 MHz radio upon diving."
        ),
        VesselSpec(
            id: "aircraft-carrier",
            name: "Fleet Aircraft Carrier",
            rarity: .legendary,
            archetype: .aircraftCarrier,
            preferredDock: .service,
            sfSymbol: "airplane",
            lengthMeters: 332,
            beamMeters: 76,
            maxSpeedKnots: 30.0,
            hornFundamentalHz: 73,
            sampleMidPrefix: "366",
            hullColor: RGBColorTriplet(0.38, 0.43, 0.48),
            accentColor: RGBColorTriplet(0.92, 0.92, 0.90),
            kidSummary: "A floating airport at sea with an angled runway and radar tower rising on its starboard side.",
            engineeringNotes: "Angled flight deck carrier; frequently operates in EMCON (AIS silent) outside harbor approach lanes."
        ),
        VesselSpec(
            id: "polynesian-voyaging-canoe",
            name: "Double-Hull Voyaging Canoe",
            rarity: .legendary,
            archetype: .voyagingCanoe,
            preferredDock: .research,
            sfSymbol: "star.circle.fill",
            lengthMeters: 19,
            beamMeters: 6,
            maxSpeedKnots: 11.5,
            hornFundamentalHz: 196,
            sampleMidPrefix: "367",
            hullColor: RGBColorTriplet(0.68, 0.34, 0.18),
            accentColor: RGBColorTriplet(0.94, 0.86, 0.70),
            kidSummary: "Navigates thousands of miles across the Pacific using only the stars, sun, ocean swells, and seabirds!",
            engineeringNotes: "Tribute to Hōkūleʻa in Honolulu; pairs ancient non-instrument wayfinding with an escort safety transponder."
        ),
        VesselSpec(
            id: "rotor-sail-freighter",
            name: "Flettner Rotor Wind Ship",
            rarity: .legendary,
            archetype: .researchVessel,
            preferredDock: .cargo,
            sfSymbol: "tornado",
            lengthMeters: 185,
            beamMeters: 30,
            maxSpeedKnots: 16.5,
            hornFundamentalHz: 98,
            sampleMidPrefix: "211",
            hullColor: RGBColorTriplet(0.18, 0.58, 0.44),
            accentColor: RGBColorTriplet(0.95, 0.96, 0.96),
            kidSummary: "Four spinning white towers on its deck turn ocean wind into forward push using physics magic!",
            engineeringNotes: "Harnesses the Magnus effect via spinning vertical cylinders to cut propulsion fuel burn by up to 25%."
        ),
        VesselSpec(
            id: "antarctic-flagship",
            name: "Aurora Polar Flagship",
            rarity: .legendary,
            archetype: .icebreaker,
            preferredDock: .research,
            sfSymbol: "sparkles.rectangle.stack.fill",
            lengthMeters: 156,
            beamMeters: 30,
            maxSpeedKnots: 17.5,
            hornFundamentalHz: 82,
            sampleMidPrefix: "257",
            hullColor: RGBColorTriplet(0.88, 0.30, 0.22),
            accentColor: RGBColorTriplet(0.20, 0.68, 0.84),
            kidSummary: "Built to winter inside frozen Antarctic bays under glowing green southern lights.",
            engineeringNotes: "Hybrid icebreaker carrying dual helidecks, moon-pool ROV hangar, and redundant satellite/VHF telemetry."
        ),

        // MARK: - 3 MYSTERY DISCOVERIES
        VesselSpec(
            id: "sunken-treasure-galleon",
            name: "17th-Century Manila Galleon",
            rarity: .mystery,
            archetype: .shipwreck,
            preferredDock: .research,
            sfSymbol: "shippingbox.and.arrow.backward.fill",
            lengthMeters: 48,
            beamMeters: 14,
            maxSpeedKnots: 0.0,
            hornFundamentalHz: 164,
            sampleMidPrefix: "993",
            hullColor: RGBColorTriplet(0.36, 0.28, 0.18),
            accentColor: RGBColorTriplet(0.92, 0.76, 0.28),
            kidSummary: "Resting on a sandy reef surrounded by sea turtles and shimmering golden coins!",
            engineeringNotes: "Marked by a virtual AIS Aid-to-Navigation (`993xxxxxx` MMSI) after side-scan sonar discovery."
        ),
        VesselSpec(
            id: "phantom-fog-schooner",
            name: "The Ghost Contact",
            rarity: .mystery,
            archetype: .ghostSchooner,
            preferredDock: .research,
            sfSymbol: "waveform.path.ecg",
            lengthMeters: 52,
            beamMeters: 11,
            maxSpeedKnots: 15.0,
            hornFundamentalHz: 138,
            sampleMidPrefix: "000",
            hullColor: RGBColorTriplet(0.45, 0.78, 0.88),
            accentColor: RGBColorTriplet(0.82, 0.94, 0.98),
            kidSummary: "A shimmering misty ship that appears when radio waves bounce off storm clouds!",
            engineeringNotes: "Tropospheric VHF ducting & multipath reflection artifact carrying corrupted NMEA XOR checksums (`*FF`) and `hdg=511`."
        ),
        VesselSpec(
            id: "solar-wave-glider",
            name: "Autonomous Wave Glider",
            rarity: .mystery,
            archetype: .voyagingCanoe,
            preferredDock: .research,
            sfSymbol: "sun.max.fill",
            lengthMeters: 9,
            beamMeters: 3,
            maxSpeedKnots: 4.5,
            hornFundamentalHz: 392,
            sampleMidPrefix: "366",
            hullColor: RGBColorTriplet(0.96, 0.64, 0.14),
            accentColor: RGBColorTriplet(0.16, 0.30, 0.52),
            kidSummary: "A tiny solar-powered surfboard robot that crosses entire oceans all by itself, listening to whales!",
            engineeringNotes: "Converts vertical wave orbital motion into forward thrust via tethered subsea wings while solar panels power low-wattage AIS."
        )
    ]

    public static func spec(forId id: String) -> VesselSpec {
        all.first(where: { $0.id == id }) ?? all[0]
    }

    public static func specs(matching rarity: VesselRarity) -> [VesselSpec] {
        all.filter { $0.rarity == rarity }
    }
}

private extension ProceduralHullArchetype {
    static var cargoShipAlias: ProceduralHullArchetype { .containerShip }
}
