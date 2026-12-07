import Foundation

/// Fast, 100% deterministic SplitMix64 pseudo-random number generator.
/// Guarantees identical harbor traffic, weather, wildlife, and Offline Daily Challenges
/// across every iPhone and iPad with zero network calls or AI dependencies.
public struct DeterministicRNG: RandomNumberGenerator, Sendable, Codable, Equatable {
    public private(set) var state: UInt64

    public init(seed: UInt64) {
        self.state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    public init(restoringState exactState: UInt64) {
        self.state = exactState == 0 ? 0x9E3779B97F4A7C15 : exactState
    }

    /// Generates an identical offline seed for all players worldwide from a calendar date (YYYYMMDD).
    public static func dailySeed(for date: Date = Date(), calendar: Calendar = Calendar(identifier: .gregorian)) -> UInt64 {
        let comps = calendar.dateComponents([.year, .month, .day], from: date)
        let y = UInt64(comps.year ?? 2026)
        let m = UInt64(comps.month ?? 1)
        let d = UInt64(comps.day ?? 1)
        let dateStamp = y * 10_000 + m * 100 + d
        // Mix with golden-ratio constant
        return dateStamp &* 0x9E3779B97F4A7C15 ^ 0xC6BC279692B5C323
    }

    public static func dailyDateCode(for date: Date = Date(), calendar: Calendar = Calendar(identifier: .gregorian)) -> String {
        let comps = calendar.dateComponents([.year, .month, .day], from: date)
        let y = comps.year ?? 2026
        let m = comps.month ?? 1
        let d = comps.day ?? 1
        return String(format: "%04d-%02d-%02d", y, m, d)
    }

    public mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    /// Returns a Double in [0.0, 1.0).
    public mutating func nextUnit() -> Double {
        let upper53 = next() >> 11
        return Double(upper53) / Double(1 << 53)
    }

    /// Returns a Double in [min, max].
    public mutating func nextDouble(in range: ClosedRange<Double>) -> Double {
        return range.lowerBound + (range.upperBound - range.lowerBound) * nextUnit()
    }

    /// Returns an Int in [min, max].
    public mutating func nextInt(in range: ClosedRange<Int>) -> Int {
        let span = UInt64(max(1, range.upperBound - range.lowerBound + 1))
        let offset = Int(next() % span)
        return range.lowerBound + offset
    }

    public mutating func nextBool(probability: Double = 0.5) -> Bool {
        return nextUnit() < probability
    }

    public mutating func pick<T>(from items: [T]) -> T? {
        guard !items.isEmpty else { return nil }
        let idx = nextInt(in: 0...(items.count - 1))
        return items[idx]
    }
}
