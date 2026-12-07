import Foundation

public enum WildlifeSpecies: String, Codable, CaseIterable, Sendable {
    case humpbackMother = "Humpback Whale"
    case humpbackCalf = "Baby Humpback Calf"
    case spinnerDolphins = "Spinner Dolphin Pod"
    case greenSeaTurtle = "Green Sea Turtle"
    case baskingShark = "Gentle Basking Shark"
    case emperorPenguins = "Swimming Penguins"

    public var sfSymbol: String {
        switch self {
        case .humpbackMother, .humpbackCalf:
            return "water.waves"
        case .spinnerDolphins:
            return "fish.circle.fill"
        case .greenSeaTurtle:
            return "tortoise.fill"
        case .baskingShark:
            return "triangle.tophalf.filled"
        case .emperorPenguins:
            return "bird.fill"
        }
    }

    public var funFact: String {
        switch self {
        case .humpbackMother:
            return "Humpback mothers sing low ocean songs that travel for miles underwater to guide their calves."
        case .humpbackCalf:
            return "A baby humpback whale stays close to its mama and surfaces every few minutes for a breath!"
        case .spinnerDolphins:
            return "Spinner dolphins leap high out of Hawaiian bays and spin up to seven times in mid-air!"
        case .greenSeaTurtle:
            return "Honu (green sea turtles) glide over shallow coral reefs and nap on warm underwater ledges."
        case .baskingShark:
            return "Despite its giant dorsal fin, the basking shark is a gentle plankton filter-feeder."
        case .emperorPenguins:
            return "Emperor penguins ”fly” underwater at 15 miles per hour before popping onto ice floes!"
        }
    }
}

public struct MarineAnimalEntity: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let species: WildlifeSpecies
    public var position: HarborMeterPoint
    public var headingDegrees: Double
    public var speedKnots: Double
    public var discoveredByPlayer: Bool
    public var reunitedWithMother: Bool

    public init(
        id: UUID = UUID(),
        species: WildlifeSpecies,
        position: HarborMeterPoint,
        headingDegrees: Double,
        speedKnots: Double,
        discoveredByPlayer: Bool = false,
        reunitedWithMother: Bool = false
    ) {
        self.id = id
        self.species = species
        self.position = position
        self.headingDegrees = headingDegrees
        self.speedKnots = speedKnots
        self.discoveredByPlayer = discoveredByPlayer
        self.reunitedWithMother = reunitedWithMother
    }
}
