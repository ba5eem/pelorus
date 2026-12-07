import Foundation
import SceneKit
import UIKit
import PelorusCore

/// Manages the live 3D `SCNScene` and `worldRootNode` shared across Harbor Diorama, Lighthouse Watch, and Seated Tabletop AR.
@MainActor
public final class HarborSceneController {
    public let scene = SCNScene()
    public let worldRootNode = SCNNode()

    private let staticHarborGroup = SCNNode()
    private let dynamicEntitiesGroup = SCNNode()
    private let transientOverlaysGroup = SCNNode()
    private let sunLightNode = SCNNode()
    private let ambientLightNode = SCNNode()
    private var oceanMaterial = SCNMaterial()

    private var currentHarborId: String = ""
    private var currentTimeOfDay: TimeOfDay?
    private var currentWeather: WeatherCondition?

    private var dockRingNodes: [String: SCNNode] = [:]
    private var vesselNodes: [UUID: SCNNode] = [:]
    private var vesselSelectionRings: [UUID: SCNNode] = [:]
    private var vesselRouteLines: [UUID: SCNNode] = [:]
    private var wildlifeNodes: [UUID: SCNNode] = [:]
    private var lighthouseHeads: [(node: SCNNode, rpm: Double)] = []
    private var weatherParticleNode: SCNNode?
    private var pelorusBeamNode: SCNNode?

    public init() {
        scene.rootNode.addChildNode(worldRootNode)
        worldRootNode.addChildNode(staticHarborGroup)
        worldRootNode.addChildNode(dynamicEntitiesGroup)
        worldRootNode.addChildNode(transientOverlaysGroup)
        setupLights()
        setupPelorusBeamNode()
    }

    private func setupLights() {
        let sun = SCNLight()
        sun.type = .directional
        sun.intensity = 1180
        sun.castsShadow = true
        sun.shadowMode = .deferred
        sun.shadowRadius = 4.0
        sun.shadowColor = UIColor(white: 0.0, alpha: 0.28)
        sunLightNode.light = sun
        sunLightNode.eulerAngles = SCNVector3(-0.88, 0.52, 0)
        worldRootNode.addChildNode(sunLightNode)

        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = 540
        ambientLightNode.light = ambient
        worldRootNode.addChildNode(ambientLightNode)
    }

    private func setupPelorusBeamNode() {
        // Golden dielectric hydrographic sighting sector projected across the harbor water!
        let beamHolder = SCNNode()
        beamHolder.position = SCNVector3(0, 0.32, -135)

        let sectorLength: CGFloat = 430.0
        let cone = SCNCone(topRadius: 2.0, bottomRadius: 155.0, height: sectorLength)
        let mat = SCNMaterial()
        mat.lightingModel = .constant
        mat.diffuse.contents = UIColor(red: 0.88, green: 0.70, blue: 0.30, alpha: 0.17)
        mat.isDoubleSided = true
        mat.writesToDepthBuffer = false
        cone.materials = [mat]

        let coneNode = SCNNode(geometry: cone)
        coneNode.eulerAngles.x = -.pi / 2
        coneNode.scale = SCNVector3(1.0, 0.03, 1.0) // Flattened dielectric light fan across water surface
        coneNode.position = SCNVector3(0, 0, -Float(sectorLength * 0.5))
        beamHolder.addChildNode(coneNode)

        // Central engraved gold bearing sight-line
        let centerRay = SCNBox(width: 1.1, height: 0.15, length: sectorLength, chamferRadius: 0.1)
        let rayMat = SCNMaterial()
        rayMat.lightingModel = .constant
        rayMat.diffuse.contents = UIColor(red: 0.96, green: 0.80, blue: 0.38, alpha: 0.52)
        rayMat.writesToDepthBuffer = false
        centerRay.materials = [rayMat]
        let rayNode = SCNNode(geometry: centerRay)
        rayNode.position = SCNVector3(0, 0.08, -Float(sectorLength * 0.5))
        beamHolder.addChildNode(rayNode)

        beamHolder.isHidden = true
        worldRootNode.addChildNode(beamHolder)
        self.pelorusBeamNode = beamHolder
    }

    public func syncWithModel(_ model: PelorusAppModel, isARTabletop: Bool, reduceMotion: Bool = false) {
        if currentHarborId != model.harbor.id {
            rebuildStaticHarbor(model.harbor)
            currentHarborId = model.harbor.id
        }

        if currentTimeOfDay != model.timeOfDay || currentWeather != model.weather {
            applyAtmosphere(
                harbor: model.harbor,
                time: model.timeOfDay,
                weather: model.weather,
                transparentSky: isARTabletop
            )
            currentTimeOfDay = model.timeOfDay
            currentWeather = model.weather
        } else if isARTabletop {
            scene.background.contents = UIColor.clear
        }

        let t = Float(model.engine.elapsedSeconds)
        let isNight = (model.timeOfDay == .night)

        // Rotate lighthouse beams
        for item in lighthouseHeads {
            item.node.eulerAngles.y = -t * Float(item.rpm * .pi / 30.0)
        }

        // Pulse hovered / matching pier mooring rings during wake painting!
        let activeDragDockCategory: DockCategory? = model.draggingSourceVesselId.flatMap { srcId in
            model.vessels.first(where: { $0.id == srcId })?.requiredDockCategory
        }
        for dock in model.harbor.docks {
            if let ringNode = dockRingNodes[dock.id] {
                let isHovered = (model.hoveredDockIdDuringDrag == dock.id)
                let isMatchingTarget = (activeDragDockCategory == dock.category)
                let pulse: Float = isHovered
                    ? 1.32
                    : (isMatchingTarget ? (1.08 + 0.10 * sin(t * 5.5)) : 1.0)
                ringNode.scale = SCNVector3(pulse, 1.0, pulse)
            }
        }

        // Update 3D Golden Brass Pelorus Sighting Beam
        if let beam = pelorusBeamNode {
            beam.isHidden = !model.shouldShowBrassPelorus
            // Bearing 0° = North (-Z), +90° = East (+X) -> SceneKit Y rotation = -bearingRadians
            let rad = -Float(model.pelorus.bearingDegrees * .pi / 180.0)
            beam.eulerAngles.y = rad
        }

        // Rebuild transient overlays (live finger wake preview, tug towlines, CPA tethers, touch ripples, foghorn rings)
        transientOverlaysGroup.childNodes.forEach { $0.removeFromParentNode() }

        // 1. Live Capacitive Draft Wake Ribbon under player's finger!
        if let dragSourceId = model.draggingSourceVesselId,
           let sourceVessel = model.vessels.first(where: { $0.id == dragSourceId }),
           !model.activeDraftWakePoints.isEmpty {
            if dragSourceId == model.engine.playerCutterId,
               let towTargetId = model.hoveredTowTargetVesselId,
               let targetVessel = model.vessels.first(where: { $0.id == towTargetId }) {
                let previewTow = makeBraidedTowline(from: sourceVessel.position, to: targetVessel.position, isPreview: true)
                transientOverlaysGroup.addChildNode(previewTow)
            } else {
                let previewSpline = WakeSplineEngine.buildWakeWaypoints(
                    start: sourceVessel.position,
                    rawInputPoints: model.activeDraftWakePoints,
                    destinationOverride: model.hoveredDockIdDuringDrag.flatMap { dId in
                        model.harbor.docks.first(where: { $0.id == dId })?.position
                    },
                    islands: model.harbor.islands
                )
                let ribbon = makeWakeSplineRibbon(
                    from: sourceVessel.position,
                    waypoints: previewSpline,
                    category: sourceVessel.requiredDockCategory,
                    isBioluminescentNight: isNight,
                    isLiveDraft: true
                )
                transientOverlaysGroup.addChildNode(ribbon)
            }
        }

        // 2. Wordless First-Launch Shimmer Cue (Voyage 1 before first docking — zero text tutorial!)
        if model.engine.activeMission?.id == "first-wake",
           model.completedObjectives == 0,
           model.draggingSourceVesselId == nil,
           let ferry = model.vessels.first(where: { $0.id != model.engine.playerCutterId && $0.wakeWaypoints.isEmpty }),
           let targetDock = model.harbor.docks.first(where: { $0.category == ferry.requiredDockCategory }) {
            let hintPoints = WakeSplineEngine.buildAutoAssistSpline(
                from: ferry.position,
                to: targetDock.position,
                islands: model.harbor.islands
            )
            let shimmer = makeWakeSplineRibbon(
                from: ferry.position,
                waypoints: hintPoints,
                category: ferry.requiredDockCategory,
                isBioluminescentNight: false,
                isLiveDraft: false,
                alphaOverride: CGFloat(0.24 + 0.16 * abs(sin(t * 2.6)))
            )
            transientOverlaysGroup.addChildNode(shimmer)
        }

        // 3. Active Physical Braided Yellow Tugboat Towlines
        for tow in model.towlines {
            if let tug = model.vessels.first(where: { $0.id == tow.tugVesselId }),
               let target = model.vessels.first(where: { $0.id == tow.distressedVesselId }) {
                let hawser = makeBraidedTowline(from: tug.position, to: target.position, isPreview: !tow.isLatched)
                transientOverlaysGroup.addChildNode(hawser)
            }
        }

        // 4. Amber CPA Near-Miss Bow-to-Bow Tethers (Visualized Collision Foresight)
        for warning in model.warnings {
            if let shipA = model.vessels.first(where: { $0.id == warning.vesselA }),
               let shipB = model.vessels.first(where: { $0.id == warning.vesselB }) {
                let tether = makeCPATether(from: shipA.position, to: shipB.position, pulsePhase: t)
                transientOverlaysGroup.addChildNode(tether)
            }
        }

        // 5. Finger Water Touch Ripples
        let now = model.engine.elapsedSeconds
        for ripple in model.waterRipples {
            let age = max(0, min(1.4, now - ripple.birthTime))
            let radius = CGFloat(3.5 + age * 18.0)
            let alpha = CGFloat(max(0, 0.72 * (1.0 - age / 1.4)))
            let ring = makeWaterSurfaceRing(
                at: ripple.point,
                radius: radius,
                color: isNight
                    ? UIColor(red: 0.23, green: 0.95, blue: 0.85, alpha: alpha)
                    : UIColor(red: 0.68, green: 0.96, blue: 0.98, alpha: alpha)
            )
            transientOverlaysGroup.addChildNode(ring)
        }

        // 6. Sync Vessels
        let activeIds = Set(model.vessels.map(\.id))
        for (id, node) in vesselNodes where !activeIds.contains(id) {
            node.removeFromParentNode()
            vesselNodes.removeValue(forKey: id)
            vesselSelectionRings[id]?.removeFromParentNode()
            vesselSelectionRings.removeValue(forKey: id)
            vesselRouteLines[id]?.removeFromParentNode()
            vesselRouteLines.removeValue(forKey: id)
        }

        for vessel in model.vessels {
            let vNode: SCNNode
            if let existing = vesselNodes[vessel.id] {
                vNode = existing
            } else {
                let spec = VesselCatalog.spec(forId: vessel.specId)
                let built = ProceduralShipMeshes.makeVesselNode(for: spec, scale: 1.0)
                built.name = "hit_vessel_\(vessel.id.uuidString)"

                // Buoyant water ring beneath hull
                let ringGeo = SCNTorus(ringRadius: 7.5, pipeRadius: 0.50)
                let ringMat = SCNMaterial()
                ringMat.lightingModel = .constant
                let ringColor = vessel.state == .disabledDrifting
                    ? UIColor(red: 1.0, green: 0.34, blue: 0.20, alpha: 0.92)
                    : PelorusTheme.uiColor(for: vessel.requiredDockCategory).withAlphaComponent(0.80)
                ringMat.diffuse.contents = ringColor
                ringGeo.materials = [ringMat]
                let ringNode = SCNNode(geometry: ringGeo)
                ringNode.position.y = 0.25
                built.addChildNode(ringNode)
                vesselSelectionRings[vessel.id] = ringNode

                // Floating 3D Geometric Emblem above vessel (● / ▲ / ■ / ✚) for instant pre-literate matching
                if spec.archetype != .shipwreck {
                    let badgeCategory: DockCategory = (vessel.id == model.engine.playerCutterId)
                        ? .service
                        : vessel.requiredDockCategory
                    let badge = ProceduralShipMeshes.makeGeometricEmblemNode(for: badgeCategory, scale: 0.55)
                    badge.position = SCNVector3(0, 8.6, 0)
                    built.addChildNode(badge)
                }

                dynamicEntitiesGroup.addChildNode(built)
                vesselNodes[vessel.id] = built
                vNode = built
            }

            let waveAmp: Float = reduceMotion ? 0.0 : 1.0
            let waveBob = sin(t * 2.2 + Float(vessel.position.x * 0.05)) * 0.25 * waveAmp
            let waveRoll = sin(t * 1.7 + Float(vessel.position.z * 0.04)) * 0.045 * waveAmp
            vNode.position = SCNVector3(Float(vessel.position.x), waveBob, Float(vessel.position.z))
            vNode.eulerAngles = SCNVector3(0, -Float(vessel.headingDegrees * .pi / 180.0), waveRoll)

            // Fog Concealment vs. Brass Pelorus Sighting Reveal + Visualized Foghorn Rings (Deaf/HoH Accessibility)
            if !vessel.isVisiblyRevealed {
                vNode.opacity = 0.09
                let pulsePhase = Double((t * 0.85 + Float(abs(vessel.position.x) * 0.01)).truncatingRemainder(dividingBy: 1.0))
                let fogRing = makeWaterSurfaceRing(
                    at: vessel.position,
                    radius: CGFloat(6.0 + pulsePhase * 22.0),
                    color: UIColor(white: 0.95, alpha: CGFloat(0.60 * (1.0 - pulsePhase)))
                )
                transientOverlaysGroup.addChildNode(fogRing)
            } else if vessel.isGhostSignal {
                // Shimmering multipath radar ghost dissolving inside the Pelorus beam!
                vNode.opacity = CGFloat(max(0.12, 0.72 * (1.0 - vessel.ghostDissolveProgress)))
            } else {
                vNode.opacity = 1.0
            }

            // Distress SOS beacon ring for drifting vessels
            if vessel.state == .disabledDrifting {
                let sosPhase = Double((t * 1.4).truncatingRemainder(dividingBy: 1.0))
                let sosRing = makeWaterSurfaceRing(
                    at: vessel.position,
                    radius: CGFloat(8.0 + sosPhase * 18.0),
                    color: UIColor(red: 1.0, green: 0.42, blue: 0.20, alpha: CGFloat(0.75 * (1.0 - sosPhase)))
                )
                transientOverlaysGroup.addChildNode(sosRing)
            }

            if let ring = vesselSelectionRings[vessel.id] {
                let isSel = (model.selectedVesselId == vessel.id || model.draggingSourceVesselId == vessel.id)
                let scale: Float = isSel ? 1.36 : 1.0
                ring.scale = SCNVector3(scale, 1.0, scale)
            }

            // Committed Multi-Point Curved Seafoam / Bioluminescent Wake Ribbon!
            vesselRouteLines[vessel.id]?.removeFromParentNode()
            if !vessel.wakeWaypoints.isEmpty {
                let wakeNode = makeWakeSplineRibbon(
                    from: vessel.position,
                    waypoints: vessel.wakeWaypoints,
                    category: vessel.requiredDockCategory,
                    isBioluminescentNight: isNight,
                    isLiveDraft: false
                )
                dynamicEntitiesGroup.addChildNode(wakeNode)
                vesselRouteLines[vessel.id] = wakeNode
            } else if let wp = vessel.customWaypoint {
                let wakeNode = makeWakeSplineRibbon(
                    from: vessel.position,
                    waypoints: [wp],
                    category: vessel.requiredDockCategory,
                    isBioluminescentNight: isNight,
                    isLiveDraft: false
                )
                dynamicEntitiesGroup.addChildNode(wakeNode)
                vesselRouteLines[vessel.id] = wakeNode
            }
        }

        // 7. Sync Marine Wildlife
        let activeAnimalIds = Set(model.wildlife.map(\.id))
        for (id, node) in wildlifeNodes where !activeAnimalIds.contains(id) {
            node.removeFromParentNode()
            wildlifeNodes.removeValue(forKey: id)
        }

        for animal in model.wildlife {
            let aNode: SCNNode
            if let existing = wildlifeNodes[animal.id] {
                aNode = existing
            } else {
                let built = ProceduralShipMeshes.makeWildlifeNode(for: animal.species)
                built.name = "hit_animal_\(animal.id.uuidString)"
                dynamicEntitiesGroup.addChildNode(built)
                wildlifeNodes[animal.id] = built
                aNode = built
            }
            let breachBob = reduceMotion
                ? Float(0.5)
                : abs(sin(t * 1.9 + Float(animal.position.x * 0.03))) * (animal.species == .spinnerDolphins ? 2.4 : 0.85)
            aNode.position = SCNVector3(Float(animal.position.x), breachBob, Float(animal.position.z))
            aNode.eulerAngles.y = -Float(animal.headingDegrees * .pi / 180.0)
        }
    }

    private func rebuildStaticHarbor(_ harbor: HarborEnvironment) {
        staticHarborGroup.childNodes.forEach { $0.removeFromParentNode() }
        dockRingNodes.removeAll()
        lighthouseHeads.removeAll()

        // 1. Stylized Ocean Plane (640m x 640m miniature sea)
        let seaPlane = SCNPlane(width: 640, height: 640)
        oceanMaterial = SCNMaterial()
        oceanMaterial.lightingModel = .physicallyBased
        oceanMaterial.diffuse.contents = PelorusTheme.uiColor(harbor.deepWaterColor)
        oceanMaterial.roughness.contents = 0.20
        oceanMaterial.metalness.contents = 0.14
        seaPlane.materials = [oceanMaterial]

        let seaNode = SCNNode(geometry: seaPlane)
        seaNode.name = "hit_water"
        seaNode.eulerAngles.x = -.pi / 2
        staticHarborGroup.addChildNode(seaNode)

        // 2. Translucent Aquamarine Reef Shallows + Surf-Ringed Terraced Islands
        for island in harbor.islands {
            let lagoon = SCNCylinder(radius: CGFloat(island.radiusMeters * 1.36), height: 0.24)
            lagoon.radialSegmentCount = 22
            let lagMat = SCNMaterial()
            lagMat.lightingModel = .physicallyBased
            lagMat.diffuse.contents = PelorusTheme.uiColor(harbor.shallowLagoonColor, alpha: 0.76)
            lagMat.roughness.contents = 0.22
            lagoon.materials = [lagMat]
            let lagNode = SCNNode(geometry: lagoon)
            lagNode.position = SCNVector3(Float(island.center.x), 0.05, Float(island.center.z))
            staticHarborGroup.addChildNode(lagNode)

            let islandNode = ProceduralShipMeshes.makeIslandNode(
                island,
                primary: harbor.terrainPrimaryColor,
                accent: harbor.terrainAccentColor
            )
            staticHarborGroup.addChildNode(islandNode)
        }

        // 3. Docks with 3D Geometric Emblems (● ▲ ■ ✚)
        for dock in harbor.docks {
            let dockNode = ProceduralShipMeshes.makeDockNode(dock)
            if let ring = dockNode.childNode(withName: "dock_ring_\(dock.id)", recursively: true) {
                dockRingNodes[dock.id] = ring
            }
            staticHarborGroup.addChildNode(dockNode)
        }

        // 4. Sweeping Fresnel Lighthouses
        for beacon in harbor.lighthouses {
            let built = ProceduralShipMeshes.makeLighthouseNode(beacon)
            staticHarborGroup.addChildNode(built.root)
            lighthouseHeads.append((built.rotatingHead, beacon.sweepRPM))
        }
    }

    private func applyAtmosphere(
        harbor: HarborEnvironment,
        time: TimeOfDay,
        weather: WeatherCondition,
        transparentSky: Bool
    ) {
        let skyColor: UIColor
        switch time {
        case .day:
            skyColor = weather == .storm
                ? UIColor(red: 0.17, green: 0.25, blue: 0.34, alpha: 1.0)
                : UIColor(red: 0.54, green: 0.79, blue: 0.93, alpha: 1.0)
            sunLightNode.light?.intensity = weather == .storm ? 640 : 1240
            sunLightNode.light?.color = UIColor(red: 1.0, green: 0.98, blue: 0.92, alpha: 1.0)
            ambientLightNode.light?.intensity = 590
            ambientLightNode.light?.color = UIColor(red: 0.80, green: 0.90, blue: 0.97, alpha: 1.0)

        case .sunset:
            skyColor = UIColor(red: 0.90, green: 0.54, blue: 0.38, alpha: 1.0)
            sunLightNode.light?.intensity = 1020
            sunLightNode.light?.color = UIColor(red: 1.0, green: 0.70, blue: 0.42, alpha: 1.0)
            ambientLightNode.light?.intensity = 500
            ambientLightNode.light?.color = UIColor(red: 0.62, green: 0.48, blue: 0.58, alpha: 1.0)

        case .night:
            // High-legibility Starlit Bioluminescent Night (fixes Alto dark-obstacle complaint!)
            skyColor = UIColor(red: 0.04, green: 0.09, blue: 0.18, alpha: 1.0)
            sunLightNode.light?.intensity = 420
            sunLightNode.light?.color = UIColor(red: 0.62, green: 0.80, blue: 1.0, alpha: 1.0)
            ambientLightNode.light?.intensity = 390
            ambientLightNode.light?.color = UIColor(red: 0.30, green: 0.44, blue: 0.60, alpha: 1.0)
        }

        scene.background.contents = transparentSky ? UIColor.clear : skyColor
        oceanMaterial.diffuse.contents = PelorusTheme.uiColor(harbor.deepWaterColor)

        if transparentSky {
            scene.fogEndDistance = 0
        } else {
            scene.fogColor = skyColor
            switch weather {
            case .clear:
                scene.fogStartDistance = 380
                scene.fogEndDistance = 820
            case .fog:
                scene.fogColor = UIColor(red: 0.76, green: 0.82, blue: 0.86, alpha: 1.0)
                scene.fogStartDistance = 125
                scene.fogEndDistance = 420
            case .storm:
                scene.fogStartDistance = 165
                scene.fogEndDistance = 500
            case .snow:
                scene.fogStartDistance = 190
                scene.fogEndDistance = 540
            }
        }

        weatherParticleNode?.removeFromParentNode()
        if (weather == .storm || weather == .snow) && !ProcessInfo.processInfo.isLowPowerModeEnabled {
            let ps = SCNParticleSystem()
            ps.birthRate = weather == .storm ? 520 : 240
            ps.particleLifeSpan = weather == .storm ? 1.4 : 3.8
            ps.emitterShape = SCNBox(width: 420, height: 1, length: 420, chamferRadius: 0)
            ps.emittingDirection = SCNVector3(0, -1, 0)
            ps.particleVelocity = weather == .storm ? 92 : 18
            ps.particleSize = weather == .storm ? 0.32 : 0.80
            ps.particleColor = weather == .storm
                ? UIColor(red: 0.78, green: 0.88, blue: 0.98, alpha: 0.42)
                : UIColor(white: 0.98, alpha: 0.78)

            let emitterNode = SCNNode()
            emitterNode.position = SCNVector3(0, 95, 0)
            emitterNode.addParticleSystem(ps)
            staticHarborGroup.addChildNode(emitterNode)
            weatherParticleNode = emitterNode
        }
    }

    // MARK: - Curved Wake Ribbons, Braided Towlines, CPA Tethers & Acoustic Rings

    private func makeWakeSplineRibbon(
        from start: HarborMeterPoint,
        waypoints: [HarborMeterPoint],
        category: DockCategory,
        isBioluminescentNight: Bool,
        isLiveDraft: Bool,
        alphaOverride: CGFloat? = nil
    ) -> SCNNode {
        let group = SCNNode()
        var chain = [start]
        chain.append(contentsOf: waypoints)
        guard chain.count >= 2 else { return group }

        let baseColor: UIColor = isBioluminescentNight
            ? UIColor(red: 0.23, green: 0.95, blue: 0.85, alpha: 1.0)
            : PelorusTheme.uiColor(for: category)
        let seafoamTint: UIColor = isBioluminescentNight
            ? baseColor
            : UIColor(red: 0.95, green: 0.98, blue: 1.0, alpha: 1.0)

        let alpha = alphaOverride ?? (isLiveDraft ? 0.92 : 0.76)
        let mat = SCNMaterial()
        mat.lightingModel = .constant
        mat.diffuse.contents = (isLiveDraft ? seafoamTint : baseColor).withAlphaComponent(alpha)

        let dashStyle = category.wakeDashStyle

        for idx in 0..<(chain.count - 1) {
            // Triple-redundant wake pattern cadence for colorblind & pre-literate clarity!
            if dashStyle == .longDash && idx % 3 == 2 { continue }

            let a = chain[idx]
            let b = chain[idx + 1]
            let dx = Float(b.x - a.x)
            let dz = Float(b.z - a.z)
            let dist = hypot(dx, dz)
            guard dist > 0.4 else { continue }

            if dashStyle == .dotted {
                let dot = SCNCylinder(radius: isLiveDraft ? 1.45 : 1.15, height: 0.28)
                dot.radialSegmentCount = 10
                dot.materials = [mat]
                let n = SCNNode(geometry: dot)
                n.position = SCNVector3(Float(a.x) + dx * 0.5, 0.36, Float(a.z) + dz * 0.5)
                group.addChildNode(n)
            } else {
                let segLen = dashStyle == .chevron ? max(1.0, dist * 0.72) : max(1.0, dist * 0.92)
                let bar = SCNBox(
                    width: isLiveDraft ? 1.85 : 1.35,
                    height: 0.26,
                    length: CGFloat(segLen),
                    chamferRadius: 0.35
                )
                bar.materials = [mat]
                let n = SCNNode(geometry: bar)
                n.position = SCNVector3(Float(a.x) + dx * 0.5, 0.36, Float(a.z) + dz * 0.5)
                n.eulerAngles.y = atan2(dx, dz)
                group.addChildNode(n)
            }
        }
        return group
    }

    private func makeBraidedTowline(
        from a: HarborMeterPoint,
        to b: HarborMeterPoint,
        isPreview: Bool
    ) -> SCNNode {
        let dx = Float(b.x - a.x)
        let dz = Float(b.z - a.z)
        let dist = max(1.0, hypot(dx, dz))
        let rope = SCNBox(width: 1.05, height: 0.35, length: CGFloat(dist), chamferRadius: 0.2)
        let mat = SCNMaterial()
        mat.lightingModel = .constant
        mat.diffuse.contents = UIColor(red: 0.98, green: 0.82, blue: 0.22, alpha: isPreview ? 0.68 : 0.95)
        rope.materials = [mat]

        let node = SCNNode(geometry: rope)
        node.position = SCNVector3(Float(a.x) + dx * 0.5, 1.35, Float(a.z) + dz * 0.5)
        node.eulerAngles.y = atan2(dx, dz)
        return node
    }

    private func makeCPATether(from a: HarborMeterPoint, to b: HarborMeterPoint, pulsePhase: Float) -> SCNNode {
        let dx = Float(b.x - a.x)
        let dz = Float(b.z - a.z)
        let dist = max(1.0, hypot(dx, dz))
        let alpha = CGFloat(0.45 + 0.40 * abs(sin(pulsePhase * 6.5)))
        let bar = SCNBox(width: 0.95, height: 0.22, length: CGFloat(dist), chamferRadius: 0.15)
        let mat = SCNMaterial()
        mat.lightingModel = .constant
        mat.diffuse.contents = UIColor(red: 1.0, green: 0.56, blue: 0.16, alpha: alpha)
        bar.materials = [mat]

        let node = SCNNode(geometry: bar)
        node.position = SCNVector3(Float(a.x) + dx * 0.5, 1.8, Float(a.z) + dz * 0.5)
        node.eulerAngles.y = atan2(dx, dz)
        return node
    }

    private func makeWaterSurfaceRing(at pt: HarborMeterPoint, radius: CGFloat, color: UIColor) -> SCNNode {
        let torus = SCNTorus(ringRadius: max(0.8, radius), pipeRadius: 0.42)
        let mat = SCNMaterial()
        mat.lightingModel = .constant
        mat.diffuse.contents = color
        mat.writesToDepthBuffer = false
        torus.materials = [mat]
        let node = SCNNode(geometry: torus)
        node.position = SCNVector3(Float(pt.x), 0.28, Float(pt.z))
        return node
    }

    // MARK: - Screen-Space Generous Hit Resolution (`56pt` Vessel Halo & `48pt` Pier Magnet)

    /// Projects a local harbor meter point `(x, 0, z)` onto 2D UIKit view coordinates.
    public func projectHarborPoint(_ pt: HarborMeterPoint, in renderer: SCNSceneRenderer) -> CGPoint {
        let worldPos = worldRootNode.convertPosition(SCNVector3(Float(pt.x), 0.5, Float(pt.z)), to: nil)
        let projected = renderer.projectPoint(worldPos)
        return CGPoint(x: CGFloat(projected.x), y: CGFloat(projected.y))
    }

    /// Intersects a 2D touch point directly against the horizontal `y = 0` ocean plane in `worldRootNode` space,
    /// guaranteeing zero drop-outs even when dragging across islands, boats, or screen bezels!
    public func unprojectTouchToOceanPlane(_ screenPt: CGPoint, in renderer: SCNSceneRenderer) -> HarborMeterPoint? {
        let nearWorld = renderer.unprojectPoint(SCNVector3(Float(screenPt.x), Float(screenPt.y), 0.0))
        let farWorld = renderer.unprojectPoint(SCNVector3(Float(screenPt.x), Float(screenPt.y), 1.0))

        let nearLocal = worldRootNode.convertPosition(nearWorld, from: nil)
        let farLocal = worldRootNode.convertPosition(farWorld, from: nil)
        let dy = farLocal.y - nearLocal.y
        guard abs(dy) > 0.0001 else { return nil }
        let t = -nearLocal.y / dy
        guard t >= 0 else { return nil }

        let ix = Double(nearLocal.x + t * (farLocal.x - nearLocal.x))
        let iz = Double(nearLocal.z + t * (farLocal.z - nearLocal.z))
        return HarborMeterPoint(
            x: max(-265.0, min(265.0, ix)),
            z: max(-265.0, min(265.0, iz))
        )
    }

    /// Finds the nearest revealed vessel within a generous `56pt` screen-space grab halo.
    public func nearestRoutableVessel(
        near screenPt: CGPoint,
        in renderer: SCNSceneRenderer,
        model: PelorusAppModel,
        maxHaloPoints: CGFloat = 56.0
    ) -> SimVesselEntity? {
        var best: SimVesselEntity?
        var bestDist = maxHaloPoints

        for vessel in model.vessels where vessel.isVisiblyRevealed && !vessel.isGhostSignal && vessel.specId != "sunken-treasure-galleon" {
            let proj = projectHarborPoint(vessel.position, in: renderer)
            let d = hypot(proj.x - screenPt.x, proj.y - screenPt.y)
            if d <= bestDist {
                bestDist = d
                best = vessel
            }
        }
        return best
    }

    /// Finds the nearest harbor pier within a generous `48pt` magnetic snap halo.
    public func nearestDock(
        near screenPt: CGPoint,
        in renderer: SCNSceneRenderer,
        model: PelorusAppModel,
        maxSnapPoints: CGFloat = 50.0
    ) -> HarborDock? {
        var best: HarborDock?
        var bestDist = maxSnapPoints
        for dock in model.harbor.docks {
            let proj = projectHarborPoint(dock.position, in: renderer)
            let d = hypot(proj.x - screenPt.x, proj.y - screenPt.y)
            if d <= bestDist {
                bestDist = d
                best = dock
            }
        }
        return best
    }

    /// Resolves a single tap on Vessel, Wildlife, Dock, or Open Water.
    public func dispatchSingleTap(at screenPt: CGPoint, in view: SCNView, to model: PelorusAppModel) {
        // 1. Check generous 52pt vessel halo first so children never miss a moving boat!
        if let vessel = nearestRoutableVessel(near: screenPt, in: view, model: model, maxHaloPoints: 52.0) {
            model.handleTappedVessel(vessel.id)
            return
        }

        // 2. Check wildlife within 48pt screen halo
        for animal in model.wildlife {
            let proj = projectHarborPoint(animal.position, in: view)
            if hypot(proj.x - screenPt.x, proj.y - screenPt.y) <= 48.0 {
                model.handleTappedWildlife(animal.id)
                return
            }
        }

        // 3. Check physical pier tap (supports Two-Tap Switch Control / AssistiveTouch routing!)
        if let dock = nearestDock(near: screenPt, in: view, model: model, maxSnapPoints: 48.0) {
            model.handleTappedDock(dock.id)
            return
        }

        // 4. SceneKit mesh fallback (e.g., sunken treasure shipwreck)
        let hits = view.hitTest(screenPt, options: [.boundingBoxOnly: false])
        for hit in hits {
            var cursor: SCNNode? = hit.node
            while let n = cursor {
                if let name = n.name, name.hasPrefix("hit_vessel_") {
                    let uuidStr = String(name.dropFirst("hit_vessel_".count))
                    if let uid = UUID(uuidString: uuidStr) {
                        model.handleTappedVessel(uid)
                        return
                    }
                }
                cursor = n.parent
            }
        }

        // 5. Open Water Touch -> Concentric turquoise ripple + marimba droplet!
        if let waterPt = unprojectTouchToOceanPlane(screenPt, in: view) {
            model.handleTappedWater(waterPt)
        }
    }
}
