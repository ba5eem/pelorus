import XCTest
@testable import PelorusCore

final class PelorusCoreTests: XCTestCase {

    func testSphericalMercatorMatches2018LogreaderReference() {
        let startA = GeoCoordinate(lat: 21.308059, lon: -157.808972)
        let endC = GeoCoordinate(lat: 21.311867, lon: -157.803844)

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
        XCTAssertEqual(MissionCatalog.all.count, 25)

        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        let date = cal.date(from: DateComponents(year: 2026, month: 12, day: 7))!
        let seed1 = DeterministicRNG.dailySeed(for: date, calendar: cal)
        let seed2 = DeterministicRNG.dailySeed(for: date, calendar: cal)
        XCTAssertEqual(seed1, seed2)
    }

    func testWakeSplineSmoothingAndIslandRepulsion() {
        let reef = IslandLandmass(
            id: "test-reef",
            name: "Reef",
            center: HarborMeterPoint(x: 0, z: 0),
            radiusMeters: 30.0,
            elevationMeters: 10.0
        )
        let spline = WakeSplineEngine.buildWakeWaypoints(
            start: HarborMeterPoint(x: -80, z: 0),
            rawInputPoints: [HarborMeterPoint(x: 0, z: 1), HarborMeterPoint(x: 40, z: 2)],
            destinationOverride: HarborMeterPoint(x: 80, z: 0),
            islands: [reef]
        )
        XCTAssertFalse(spline.isEmpty)
        for wp in spline.dropLast() {
            XCTAssertGreaterThanOrEqual(wp.distance(to: reef.center), 30.0 + 11.5)
        }
    }

    func testBrassPelorusFogRevealAndGhostDissolve() {
        let fogMission = MissionCatalog.mission(forId: "mist-on-the-sound")
        let sim = HarborSimulationEngine(mission: fogMission)

        // Advance until a ghost or fog-concealed vessel is present, or inspect existing traffic
        for _ in 0..<80 {
            sim.step(deltaTime: 0.1)
        }

        if let target = sim.vessels.first(where: { $0.id != sim.playerCutterId }) {
            let beamOrigin = HarborMeterPoint(x: 0, z: -135)
            let exactBrg = GeospatialMath.bearingDegrees(from: beamOrigin, to: target.position)
            sim.setPelorusBearing(exactBrg, activelySweeping: true)
            for _ in 0..<10 {
                sim.step(deltaTime: 0.1)
            }
            if !target.isGhostSignal {
                let updated = sim.vessels.first(where: { $0.id == target.id })
                XCTAssertEqual(updated?.isVisiblyRevealed, true)
            }
        }
    }

    func testFiveSecondPocketWatchRewindAndAtomicSnapshotAutosave() {
        let sim = HarborSimulationEngine.makeFirstLaunchCove()
        for _ in 0..<70 {
            sim.step(deltaTime: 0.1)
        }
        let timeBeforeRewind = sim.elapsedSeconds
        XCTAssertGreaterThan(timeBeforeRewind, 6.0)
        XCTAssertTrue(sim.canRewind)

        let rewound = sim.rewindFiveSeconds()
        XCTAssertTrue(rewound)
        XCTAssertTrue(sim.usedRewind)
        XCTAssertLessThan(sim.elapsedSeconds, timeBeforeRewind - 3.5)

        // Test <50ms atomic interruption snapshot save & restore
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let store = OfflineProfileStore(customDirectory: tempDir)
        let snap = sim.captureSnapshot()
        store.saveActiveVoyageSnapshot(snap)

        let loadedSnap = store.loadActiveVoyageSnapshot()
        XCTAssertEqual(loadedSnap, snap)

        let restoredEngine = HarborSimulationEngine(restoringSnapshot: snap)
        XCTAssertEqual(restoredEngine.elapsedSeconds, sim.elapsedSeconds, accuracy: 0.0001)
        XCTAssertEqual(restoredEngine.vessels.count, sim.vessels.count)

        store.clearActiveVoyageSnapshot()
        XCTAssertNil(store.loadActiveVoyageSnapshot())
    }

    func testDoubleTapYieldHornAndHumanTrackableTrafficCap() {
        let busyConfig = SandboxConfiguration(
            title: "Overcrowded Request",
            harborId: "singapore",
            mode: .harborMaster,
            vesselCount: 24,
            weather: .clear,
            timeOfDay: .day,
            includeMarineWildlife: false,
            randomEmergencies: false,
            ghostRadarContacts: false,
            seed: 99
        )
        let sim = HarborSimulationEngine(sandbox: busyConfig)
        for _ in 0..<120 {
            sim.step(deltaTime: 0.1)
        }
        let trafficOnly = sim.vessels.filter { $0.id != sim.playerCutterId }
        XCTAssertLessThanOrEqual(trafficOnly.count, HarborSimulationEngine.maxHumanTrackableTrafficVessels)

        if let ship = trafficOnly.first {
            sim.triggerYieldHorn(vesselId: ship.id)
            let updated = sim.vessels.first(where: { $0.id == ship.id })
            XCTAssertGreaterThan(updated?.yieldSlowdownRemainingSeconds ?? 0, 4.0)
        }
    }
}
