import Foundation
import SceneKit
import UIKit
import PelorusCore

/// Manages the live 3D `SCNScene` and `worldRootNode` shared across Classic, Tower 360°, and Tabletop AR views.
@MainActor
public final class HarborSceneController {
    public let scene = SCNScene()
    public let worldRootNode = SCNNode()

    private let staticHarborGroup = SCNNode()
    private let dynamicEntitiesGroup = SCNNode()
    private let sunLightNode = SCNNode()
    private let ambientLightNode = SCNNode()
    private var oceanMaterial = SCNMaterial()

    private var currentHarborId: String = ""
    private var currentTimeOfDay: TimeOfDay?
    private var currentWeather: WeatherCondition?

    private var vesselNodes: [UUID: SCNNode] = [:]
    private var vesselSelectionRings: [UUID: SCNNode] = [:]
    private var vesselRouteLines: [UUID: SCNNode] = [:]
    private var wildlifeNodes: [UUID: SCNNode] = [:]
    private var lighthouseHeads: [(node: SCNNode, rpm: Double)] = []
    private var weatherParticleNode: SCNNode?

    public init() {
        scene.rootNode.addChildNode(worldRootNode)
        worldRootNode.addChildNode(staticHarborGroup)
        worldRootNode.addChildNode(dynamicEntitiesGroup)
        setupLights()
    }

    private func setupLights() {
        let sun = SCNLight()
        sun.type = .directional
        sun.intensity = 1150
        sun.castsShadow = true
        sun.shadowMode = .deferred
        sun.shadowRadius = 4.0
        sun.shadowColor = UIColor(white: 0.0, alpha: 0.32)
        sunLightNode.light = sun
        sunLightNode.eulerAngles = SCNVector3(-0.85, 0.55, 0)
        worldRootNode.addChildNode(sunLightNode)

        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.intensity = 520
        ambientLightNode.light = ambient
        worldRootNode.addChildNode(ambientLightNode)
    }

    public func syncWithModel(_ model: PelorusAppModel, isARTabletop: Bool) {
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

        // Rotate lighthouse beams
        for item in lighthouseHeads {
            item.node.eulerAngles.y = -t * Float(item.rpm * .pi / 30.0)
        }

        // Sync Vessels
        let visibleVessels = model.vessels.filter { v in
            if model.mode == .commandCenter && model.enforceThreeMileFilter {
                return v.position.distanceFromOriginMeters <= 215.0
            }
            return true
        }
        let activeIds = Set(visibleVessels.map(\.id))

        for (id, node) in vesselNodes where !activeIds.contains(id) {
            node.removeFromParentNode()
            vesselNodes.removeValue(forKey: id)
            vesselSelectionRings[id]?.removeFromParentNode()
            vesselSelectionRings.removeValue(forKey: id)
            vesselRouteLines[id]?.removeFromParentNode()
            vesselRouteLines.removeValue(forKey: id)
        }

        for vessel in visibleVessels {
            let vNode: SCNNode
            if let existing = vesselNodes[vessel.id] {
                vNode = existing
            } else {
                let spec = VesselCatalog.spec(forId: vessel.specId)
                let built = ProceduralShipMeshes.makeVesselNode(for: spec, scale: 1.0)
                built.name = "hit_vessel_\(vessel.id.uuidString)"

                // Dock category / distress ring beneath vessel
                let ringGeo = SCNTorus(ringRadius: 7.2, pipeRadius: 0.45)
                let ringMat = SCNMaterial()
                ringMat.lightingModel = .constant
                let ringColor = vessel.state == .disabledDrifting
                    ? UIColor(red: 0.96, green: 0.28, blue: 0.20, alpha: 0.9)
                    : PelorusTheme.uiColor(for: vessel.requiredDockCategory).withAlphaComponent(0.75)
                ringMat.diffuse.contents = ringColor
                ringGeo.materials = [ringMat]
                let ringNode = SCNNode(geometry: ringGeo)
                ringNode.position.y = 0.25
                built.addChildNode(ringNode)
                vesselSelectionRings[vessel.id] = ringNode

                dynamicEntitiesGroup.addChildNode(built)
                vesselNodes[vessel.id] = built
                vNode = built
            }

            // Gentle ocean wave bob & roll
            let waveBob = sin(t * 2.2 + Float(vessel.position.x * 0.05)) * 0.25
            let waveRoll = sin(t * 1.7 + Float(vessel.position.z * 0.04)) * 0.045
            vNode.position = SCNVector3(Float(vessel.position.x), waveBob, Float(vessel.position.z))
            // In SceneKit, -Z is forward; rotating around Y by -heading aligns +90° (East) to +X!
            vNode.eulerAngles = SCNVector3(0, -Float(vessel.headingDegrees * .pi / 180.0), waveRoll)

            // Highlight selected vessel ring
            if let ring = vesselSelectionRings[vessel.id] {
                let isSel = (model.selectedVesselId == vessel.id)
                let scale: Float = isSel ? 1.38 : (model.mode == .explorer ? 0.01 : 1.0)
                ring.scale = SCNVector3(scale, 1.0, scale)
            }

            // Route line when heading to a waypoint / dock
            vesselRouteLines[vessel.id]?.removeFromParentNode()
            if let wp = vessel.customWaypoint {
                let lineNode = makeRouteLine(from: vessel.position, to: wp, category: vessel.requiredDockCategory)
                dynamicEntitiesGroup.addChildNode(lineNode)
                vesselRouteLines[vessel.id] = lineNode
            }
        }

        // Sync Marine Wildlife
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
            let breachBob = abs(sin(t * 1.9 + Float(animal.position.x * 0.03))) * (animal.species == .spinnerDolphins ? 2.4 : 0.8)
            aNode.position = SCNVector3(Float(animal.position.x), breachBob, Float(animal.position.z))
            aNode.eulerAngles.y = -Float(animal.headingDegrees * .pi / 180.0)
        }
    }

    private func rebuildStaticHarbor(_ harbor: HarborEnvironment) {
        staticHarborGroup.childNodes.forEach { $0.removeFromParentNode() }
        lighthouseHeads.removeAll()

        // 1. Stylized Ocean Plane (640m x 640m miniature sea)
        let seaPlane = SCNPlane(width: 640, height: 640)
        oceanMaterial = SCNMaterial()
        oceanMaterial.lightingModel = .physicallyBased
        oceanMaterial.diffuse.contents = PelorusTheme.uiColor(harbor.deepWaterColor)
        oceanMaterial.roughness.contents = 0.22
        oceanMaterial.metalness.contents = 0.15
        seaPlane.materials = [oceanMaterial]

        let seaNode = SCNNode(geometry: seaPlane)
        seaNode.name = "hit_water"
        seaNode.eulerAngles.x = -.pi / 2
        staticHarborGroup.addChildNode(seaNode)

        // 2. Shallow Turquoise Reefs around Islands + Terraced Islands
        for island in harbor.islands {
            let lagoon = SCNCylinder(radius: CGFloat(island.radiusMeters * 1.32), height: 0.25)
            lagoon.radialSegmentCount = 18
            let lagMat = SCNMaterial()
            lagMat.lightingModel = .physicallyBased
            lagMat.diffuse.contents = PelorusTheme.uiColor(harbor.shallowLagoonColor, alpha: 0.72)
            lagMat.roughness.contents = 0.25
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

        // 3. Docks
        for dock in harbor.docks {
            let dockNode = ProceduralShipMeshes.makeDockNode(dock)
            staticHarborGroup.addChildNode(dockNode)
        }

        // 4. Lighthouses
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
                ? UIColor(red: 0.16, green: 0.22, blue: 0.30, alpha: 1.0)
                : UIColor(red: 0.56, green: 0.78, blue: 0.92, alpha: 1.0)
            sunLightNode.light?.intensity = weather == .storm ? 580 : 1200
            sunLightNode.light?.color = UIColor(red: 1.0, green: 0.98, blue: 0.92, alpha: 1.0)
            ambientLightNode.light?.intensity = 560
            ambientLightNode.light?.color = UIColor(red: 0.78, green: 0.88, blue: 0.96, alpha: 1.0)

        case .sunset:
            skyColor = UIColor(red: 0.88, green: 0.52, blue: 0.38, alpha: 1.0)
            sunLightNode.light?.intensity = 980
            sunLightNode.light?.color = UIColor(red: 1.0, green: 0.68, blue: 0.42, alpha: 1.0)
            ambientLightNode.light?.intensity = 460
            ambientLightNode.light?.color = UIColor(red: 0.58, green: 0.44, blue: 0.56, alpha: 1.0)

        case .night:
            skyColor = UIColor(red: 0.03, green: 0.07, blue: 0.14, alpha: 1.0)
            sunLightNode.light?.intensity = 280
            sunLightNode.light?.color = UIColor(red: 0.55, green: 0.72, blue: 0.95, alpha: 1.0)
            ambientLightNode.light?.intensity = 260
            ambientLightNode.light?.color = UIColor(red: 0.24, green: 0.34, blue: 0.48, alpha: 1.0)
        }

        scene.background.contents = transparentSky ? UIColor.clear : skyColor
        oceanMaterial.diffuse.contents = PelorusTheme.uiColor(harbor.deepWaterColor)

        if transparentSky {
            scene.fogEndDistance = 0
        } else {
            scene.fogColor = skyColor
            switch weather {
            case .clear:
                scene.fogStartDistance = 360
                scene.fogEndDistance = 780
            case .fog:
                scene.fogColor = UIColor(red: 0.72, green: 0.78, blue: 0.82, alpha: 1.0)
                scene.fogStartDistance = 110
                scene.fogEndDistance = 390
            case .storm:
                scene.fogStartDistance = 150
                scene.fogEndDistance = 460
            case .snow:
                scene.fogStartDistance = 180
                scene.fogEndDistance = 520
            }
        }

        // Weather Particles (Rain / Polar Snow)
        weatherParticleNode?.removeFromParentNode()
        if weather == .storm || weather == .snow {
            let ps = SCNParticleSystem()
            ps.birthRate = weather == .storm ? 650 : 280
            ps.particleLifeSpan = weather == .storm ? 1.4 : 4.0
            ps.emitterShape = SCNBox(width: 420, height: 1, length: 420, chamferRadius: 0)
            ps.emittingDirection = SCNVector3(0, -1, 0)
            ps.particleVelocity = weather == .storm ? 95 : 18
            ps.particleSize = weather == .storm ? 0.35 : 0.85
            ps.particleColor = weather == .storm
                ? UIColor(red: 0.75, green: 0.85, blue: 0.96, alpha: 0.45)
                : UIColor(white: 0.98, alpha: 0.8)

            let emitterNode = SCNNode()
            emitterNode.position = SCNVector3(0, 95, 0)
            emitterNode.addParticleSystem(ps)
            staticHarborGroup.addChildNode(emitterNode)
            weatherParticleNode = emitterNode
        }
    }

    private func makeRouteLine(from a: HarborMeterPoint, to b: HarborMeterPoint, category: DockCategory) -> SCNNode {
        let dx = Float(b.x - a.x)
        let dz = Float(b.z - a.z)
        let dist = hypot(dx, dz)
        let bar = SCNBox(width: 0.9, height: 0.25, length: CGFloat(max(1.0, dist)), chamferRadius: 0.1)
        let mat = SCNMaterial()
        mat.lightingModel = .constant
        mat.diffuse.contents = PelorusTheme.uiColor(for: category).withAlphaComponent(0.65)
        bar.materials = [mat]

        let node = SCNNode(geometry: bar)
        node.position = SCNVector3(Float(a.x) + dx * 0.5, 0.35, Float(a.z) + dz * 0.5)
        node.eulerAngles.y = atan2(dx, dz)
        return node
    }

    /// Resolves a SceneKit `SCNHitTestResult` list into a tapped Vessel, Animal, Dock, or Water point.
    public func dispatchTapHits(_ hits: [SCNHitTestResult], to model: PelorusAppModel) {
        for hit in hits {
            var cursor: SCNNode? = hit.node
            while let n = cursor {
                if let name = n.name {
                    if name.hasPrefix("hit_vessel_") {
                        let uuidStr = String(name.dropFirst("hit_vessel_".count))
                        if let uid = UUID(uuidString: uuidStr) {
                            model.handleTappedVessel(uid)
                            return
                        }
                    } else if name.hasPrefix("hit_animal_") {
                        let uuidStr = String(name.dropFirst("hit_animal_".count))
                        if let uid = UUID(uuidString: uuidStr) {
                            model.handleTappedWildlife(uid)
                            return
                        }
                    } else if name.hasPrefix("dock_") {
                        let dockId = String(name.dropFirst("dock_".count))
                        model.handleTappedDock(dockId)
                        return
                    }
                }
                cursor = n.parent
            }
        }

        // Fallback: check water hit for waypoint navigation
        if let waterHit = hits.first(where: { $0.node.name == "hit_water" }) {
            let local = worldRootNode.convertPosition(waterHit.worldCoordinates, from: nil)
            model.handleTappedWater(HarborMeterPoint(x: Double(local.x), z: Double(local.z)))
        }
    }
}
