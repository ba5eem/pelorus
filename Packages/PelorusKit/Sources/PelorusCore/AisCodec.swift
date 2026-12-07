import Foundation

public struct AisBitSlice: Equatable, Sendable, Identifiable {
    public var id: String { field }
    public let field: String
    public let bitRange: String
    public let rawBits: String
    public let decodedValue: String
}

public struct DecodedAisFrame: Equatable, Sendable {
    public let rawSentence: String
    public let validChecksum: Bool
    public let suppliedChecksum: String
    public let expectedChecksum: String
    public let channel: String
    public let messageType: Int
    public let mmsi: String
    public let navStatusCode: Int
    public let speedOverGroundKnots: Double?
    public let longitude: Double
    public let latitude: Double
    public let courseOverGround: Double?
    public let trueHeading: Int? // nil when raw == 511 ("Not Available")
    public let bitSlices: [AisBitSlice]
}

public struct ItuMidShardInfo: Equatable, Sendable {
    public let midPrefix: String
    public let shardFilename: String
    public let countryFlag: String
    public let shardRecordCount: Int
    public let comparisonsSavedPercent: Double
}

/// Specification-accurate ITU-R M.1371 Type 1 6-bit `!AIVDM` encoder/decoder
/// and 14-shard MMSI lookup table from Baseem's 2018 `logreader` project.
/// Powers Command Center mode and authentic radio telemetry across all modes.
public enum AisCodec {
    public static let totalRegistryVessels = 64_119

    public static let midShards: [String: (country: String, records: Int)] = [
        "211": ("Germany", 1_412),
        "227": ("France", 1_890),
        "235": ("United Kingdom", 2_314),
        "244": ("Netherlands", 1_648),
        "257": ("Norway", 1_920),
        "316": ("Canada", 1_530),
        "351": ("Panama", 2_845),
        "366": ("United States", 649),
        "367": ("United States", 3_729),
        "368": ("United States", 1_402),
        "431": ("Japan", 1_540),
        "538": ("Marshall Islands", 1_120),
        "548": ("Philippines", 880),
        "563": ("Singapore", 1_690),
        "636": ("Liberia", 1_485)
    ]

    public static func resolveShard(forMMSI mmsi: String) -> ItuMidShardInfo {
        let prefix = String(mmsi.prefix(3))
        if let entry = midShards[prefix] {
            let saved = (1.0 - Double(entry.records) / Double(totalRegistryVessels)) * 100.0
            return ItuMidShardInfo(
                midPrefix: prefix,
                shardFilename: "data/\(prefix).js",
                countryFlag: entry.country,
                shardRecordCount: entry.records,
                comparisonsSavedPercent: (saved * 10.0).rounded() / 10.0
            )
        }
        return ItuMidShardInfo(
            midPrefix: prefix,
            shardFilename: "data/mmsi_db.js",
            countryFlag: "International / Aid",
            shardRecordCount: 42_655,
            comparisonsSavedPercent: 33.5
        )
    }

    public static func computeNmeaChecksum(_ bodyWithoutDelimiters: String) -> String {
        var xorVal: UInt8 = 0
        for byte in bodyWithoutDelimiters.utf8 {
            xorVal ^= byte
        }
        return String(format: "%02X", xorVal)
    }

    public static func sixBitToAsciiChar(_ value: Int) -> Character {
        let v = value & 0x3F
        let ascii = v < 40 ? (v + 48) : (v + 56)
        return Character(UnicodeScalar(ascii)!)
    }

    public static func asciiCharToSixBit(_ ch: Character) -> Int {
        guard let scalar = ch.unicodeScalars.first else { return 0 }
        var v = Int(scalar.value) - 48
        if v > 40 { v -= 8 }
        return v & 0x3F
    }

    private static func toUnsignedBits(_ value: Int, width: Int) -> String {
        let maxVal = (1 << width) - 1
        let clamped = max(0, min(maxVal, value))
        let bin = String(clamped, radix: 2)
        if bin.count >= width {
            return String(bin.suffix(width))
        }
        return String(repeating: "0", count: width - bin.count) + bin
    }

    private static func toSignedBits(_ value: Int, width: Int) -> String {
        if value >= 0 {
            return toUnsignedBits(value, width: width)
        }
        let twos = (1 << width) + value
        let bin = String(max(0, twos), radix: 2)
        if bin.count >= width {
            return String(bin.suffix(width))
        }
        return String(repeating: "1", count: width - bin.count) + bin
    }

    private static func fromSignedBits(_ bits: Substring) -> Int {
        guard let first = bits.first else { return 0 }
        let unsigned = Int(bits, radix: 2) ?? 0
        if first == "0" {
            return unsigned
        }
        return unsigned - (1 << bits.count)
    }

    /// Encodes a Class A Position Report (Message Type 1, 168 bits = 28 6-bit chars) into `!AIVDM`.
    public static func encodeType1Sentence(
        mmsi: String,
        coordinate: GeoCoordinate,
        sogKnots: Double,
        cogDegrees: Double,
        trueHeading: Int?,
        navStatusCode: Int = 0,
        channel: String = "A",
        corruptChecksum: Bool = false
    ) -> String {
        let msgType = toUnsignedBits(1, width: 6)
        let repeatInd = toUnsignedBits(0, width: 2)
        let mmsiInt = Int(mmsi) ?? 367400210
        let mmsiBits = toUnsignedBits(mmsiInt, width: 30)
        let navBits = toUnsignedBits(navStatusCode, width: 4)
        let rotBits = toSignedBits(0, width: 8)
        let sogBits = toUnsignedBits(Int((sogKnots * 10.0).rounded()), width: 10)
        let posAcc = "1"
        let lonRaw = Int((coordinate.lon * 600_000.0).rounded())
        let latRaw = Int((coordinate.lat * 600_000.0).rounded())
        let lonBits = toSignedBits(lonRaw, width: 28)
        let latBits = toSignedBits(latRaw, width: 27)
        let normCog = ((cogDegrees.truncatingRemainder(dividingBy: 360.0)) + 360.0)
            .truncatingRemainder(dividingBy: 360.0)
        let cogBits = toUnsignedBits(Int((normCog * 10.0).rounded()), width: 12)
        let hdgVal: Int
        if let h = trueHeading {
            hdgVal = ((h % 360) + 360) % 360
        } else {
            hdgVal = 511
        }
        let hdgBits = toUnsignedBits(hdgVal, width: 9)
        let utcSecBits = toUnsignedBits(24, width: 6)
        let tailBits = "00" + "000" + "0" + String(repeating: "0", count: 19)

        let stream = msgType + repeatInd + mmsiBits + navBits + rotBits + sogBits + posAcc
            + lonBits + latBits + cogBits + hdgBits + utcSecBits + tailBits

        var payload = ""
        payload.reserveCapacity(28)
        var idx = stream.startIndex
        for _ in 0..<28 {
            let nextIdx = stream.index(idx, offsetBy: 6)
            let chunk = stream[idx..<nextIdx]
            let val = Int(chunk, radix: 2) ?? 0
            payload.append(sixBitToAsciiChar(val))
            idx = nextIdx
        }

        let ch = channel == "B" ? "B" : "A"
        let body = "AIVDM,1,1,,\(ch),\(payload),0"
        let expected = computeNmeaChecksum(body)
        let crc = corruptChecksum ? (expected == "FF" ? "FE" : "FF") : expected
        return "!\(body)*\(crc)"
    }

    /// Decodes a Type 1 `!AIVDM` NMEA sentence, checking its XOR checksum and slicing all 168 bits.
    public static func decodeSentence(_ sentence: String) -> DecodedAisFrame? {
        let trimmed = sentence.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("!AIVDM"), let starIdx = trimmed.firstIndex(of: "*") else {
            return nil
        }

        let bodyStart = trimmed.index(after: trimmed.startIndex)
        let body = String(trimmed[bodyStart..<starIdx])
        let afterStar = trimmed.index(after: starIdx)
        let supplied = String(trimmed[afterStar...]).prefix(2).uppercased()
        let expected = computeNmeaChecksum(body)
        let isValid = supplied == expected

        let fields = body.split(separator: ",", omittingEmptySubsequences: false)
        guard fields.count >= 6 else { return nil }
        let channel = fields[4] == "B" ? "B" : "A"
        let payload = String(fields[5])
        guard payload.count >= 28 else { return nil }

        var bits = ""
        bits.reserveCapacity(payload.count * 6)
        for ch in payload {
            let six = toUnsignedBits(asciiCharToSixBit(ch), width: 6)
            bits.append(six)
        }

        func slice(_ start: Int, _ endInclusive: Int) -> Substring {
            let s = bits.index(bits.startIndex, offsetBy: start)
            let e = bits.index(bits.startIndex, offsetBy: endInclusive + 1)
            return bits[s..<e]
        }

        let msgType = Int(slice(0, 5), radix: 2) ?? 1
        let mmsiNum = Int(slice(8, 37), radix: 2) ?? 0
        let mmsiStr = String(format: "%09d", mmsiNum)
        let navCode = Int(slice(38, 41), radix: 2) ?? 0
        let sogRaw = Int(slice(50, 59), radix: 2) ?? 0
        let lonRaw = fromSignedBits(slice(61, 88))
        let latRaw = fromSignedBits(slice(89, 115))
        let cogRaw = Int(slice(116, 127), radix: 2) ?? 0
        let hdgRaw = Int(slice(128, 136), radix: 2) ?? 511

        let lon = (Double(lonRaw) / 600_000.0 * 1_000_000.0).rounded() / 1_000_000.0
        let lat = (Double(latRaw) / 600_000.0 * 1_000_000.0).rounded() / 1_000_000.0
        let sog = sogRaw < 1023 ? Double(sogRaw) / 10.0 : nil
        let cog = cogRaw < 3600 ? Double(cogRaw) / 10.0 : nil
        let hdg = hdgRaw < 360 ? hdgRaw : nil

        let slices: [AisBitSlice] = [
            AisBitSlice(field: "Msg Type", bitRange: "0–5", rawBits: String(slice(0, 5)), decodedValue: "Type \(msgType)"),
            AisBitSlice(field: "MMSI", bitRange: "8–37", rawBits: String(slice(8, 37)), decodedValue: mmsiStr),
            AisBitSlice(field: "SOG", bitRange: "50–59", rawBits: String(slice(50, 59)), decodedValue: sog.map { String(format: "%.1f kt", $0) } ?? "N/A"),
            AisBitSlice(field: "Longitude", bitRange: "61–88", rawBits: String(slice(61, 88)), decodedValue: String(format: "%.4f°", lon)),
            AisBitSlice(field: "Latitude", bitRange: "89–115", rawBits: String(slice(89, 115)), decodedValue: String(format: "%.4f°", lat)),
            AisBitSlice(field: "Heading", bitRange: "128–136", rawBits: String(slice(128, 136)), decodedValue: hdg.map { "\($0)°" } ?? "511 (N/A)")
        ]

        return DecodedAisFrame(
            rawSentence: trimmed,
            validChecksum: isValid,
            suppliedChecksum: supplied,
            expectedChecksum: expected,
            channel: channel,
            messageType: msgType,
            mmsi: mmsiStr,
            navStatusCode: navCode,
            speedOverGroundKnots: sog,
            longitude: lon,
            latitude: lat,
            courseOverGround: cog,
            trueHeading: hdg,
            bitSlices: slices
        )
    }
}
