import XCTest
@testable import PelorusCore

final class PelorusCoreTests: XCTestCase {

    func testSphericalMercatorMatches2018LogreaderReference() {
        let startA = GeoCoordinate(lat: 21.308059, lon: -157.808972)
        let endC = GeoCoordinate(lat: 21.311867, lon: -157.803844)

        // Note: 2018 test/test.js called transformPointToAR(startA, endC) where startA was target and endC was observer
        let projected = GeospatialMath.transformPointToAR(target: startA, observer: endC)
        XCTAssertEqual(projected.x, -570.846348, accuracy: 0.01)
        XCTAssertEqual(projected.z, 455.014875, accuracy: 0.01)
    }

    func testAivdmType1RoundTripAndGhostChecksumDetection() {
        let coord = GeoCoordinate(lat: 21.3012, lon: -157.8745)
        let validSentence = AisCodec.encodeType1Sentence(
            mmsi: "367400210",
            coordinate: coord,
            sogKnots: 8.4,
            cogDegrees: 282.0,
            trueHeading: 280,
            navStatusCode: 0,
            channel: "A",
            corruptChecksum: false
        )

        let decoded = AisCodec.decodeSentence(validSentence)
        XCTAssertNotNil(decoded)
        XCTAssertEqual(decoded?.validChecksum, true)
        XCTAssertEqual(decoded?.mmsi, "367400210")
        XCTAssertEqual(decoded?.speedOverGroundKnots ?? 0, 8.4, accuracy: 0.1)
        XCTAssertEqual(decoded?.trueHeading, 280)
        XCTAssertEqual(decoded?.latitude ?? 0, 21.3012, accuracy: 0.0001)
        XCTAssertEqual(decoded?.longitude ?? 0, -157.8745, accuracy: 0.0001)

        let ghostSentence = AisCodec.encodeType1Sentence(
            mmsi: "367400210",
            coordinate: coord,
            sogKnots: 12.0,
            cogDegrees: 90.0,
            trueHeading: nil,
            corruptChecksum: true
        )
        let ghostDecoded = AisCodec.decodeSentence(ghostSentence)
        XCTAssertNotNil(ghostDecoded)
        XCTAssertEqual(ghostDecoded?.validChecksum, false)
        XCTAssertNil(ghostDecoded?.trueHeading)
    }

    func testCPACollisionPrediction() {
        let idA = UUID()
        let idB = UUID()
        // Ship A heading East (+X) from (-50, 0); Ship B heading North (-Z) from (0, 50) at identical speed
        let cpa = GeospatialMath.computeCPA(
            idA: idA,
            posA: HarborMeterPoint(x: -50, z: 0),
            velA: (vx: 5.0, vz: 0.0),
            idB: idB,
            posB: HarborMeterPoint(x: 0, z: 50),
            velB: (vx: 0.0, vz: -5.0),
            horizonSeconds: 30.0
        )
        XCTAssertNotNil(cpa)
        XCTAssertEqual(cpa?.timeToCPASeconds ?? -1, 10.0, accuracy: 0.01)
        XCTAssertEqual(cpa?.distanceAtCPAMeters ?? -1, 0.0, accuracy: 0.01)
    }

    func testCatalogCompletenessAndDailySeedDeterminism() {
        XCTAssertEqual(VesselCatalog.all.count, 30)
        XCTAssertEqual(HarborWorldCatalog.all.count, 6)
        XCTAssertEqual(MissionCatalog.all.count, 20)

        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        let date = cal.date(from: DateComponents(year: 2026, month: 12, day: 6))!
        let seed1 = DeterministicRNG.dailySeed(for: date, calendar: cal)
        let seed2 = DeterministicRNG.dailySeed(for: date, calendar: cal)
        XCTAssertEqual(seed1, seed2)
    }

    func testSimulationModesAdvanceDeterministically() {
        let findingMama = MissionCatalog.mission(forId: "finding-mama")
        let sim = HarborSimulationEngine(mission: findingMama)
        XCTAssertEqual(sim.mode, .coastGuard)
        XCTAssertEqual(sim.wildlife.count, 2)

        for _ in 0..<20 {
            sim.step(deltaTime: 0.1)
        }
        XCTAssertGreaterThan(sim.elapsedSeconds, 1.9)
    }
}
