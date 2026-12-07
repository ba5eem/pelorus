import Foundation
import SceneKit
import UIKit
import PelorusCore

/// Builds handcrafted, stylized Monument-Valley / Townscaper low-poly 3D SceneKit models
/// for all 30 vessels, marine wildlife, islands, docks, and sweeping lighthouses.
public enum ProceduralShipMeshes {

    private static func makeMaterial(
        _ color: UIColor,
        roughness: CGFloat = 0.55,
        metalness: CGFloat = 0.08,
        emission: UIColor? = nil,
        transparency: CGFloat = 1.0
    ) -> SCNMaterial {
        let mat = SCNMaterial()
        mat.lightingModel = .physicallyBased
        mat.diffuse.contents = color
        mat.roughness.contents = roughness
        mat.metalness.contents = metalness
        mat.transparency = transparency
        if let em = emission {
            mat.emission.contents = em
        }
        return mat
    }

    private static func box(
        w: CGFloat,
        h: CGFloat,
        l: CGFloat,
        chamfer: CGFloat = 0.06,
        color: UIColor,
        emission: UIColor? = nil,
        transparency: CGFloat = 1.0
    ) -> SCNNode {
        let geo = SCNBox(width: w, height: h, length: l, chamferRadius: chamfer)
        geo.materials = [makeMaterial(color, emission: emission, transparency: transparency)]
        return SCNNode(geometry: geo)
    }

    private static func cylinder(
        r: CGFloat,
        h: CGFloat,
        color: UIColor,
        emission: UIColor? = nil
    ) -> SCNNode {
        let geo = SCNCylinder(radius: r, height: h)
        geo.radialSegmentCount = 14
        geo.materials = [makeMaterial(color, emission: emission)]
        return SCNNode(geometry: geo)
    }

    /// Builds a complete multi-part 3D ship `SCNNode` oriented with Bow facing `-Z` (North / Heading 0°).
    public static func makeVesselNode(for spec: VesselSpec, scale: CGFloat = 1.0) -> SCNNode {
        let root = SCNNode()
        root.name = "vessel_root_\(spec.id)"

        let hullUIColor = PelorusTheme.uiColor(spec.hullColor)
        let accentUIColor = PelorusTheme.uiColor(spec.accentColor)
        let cabinWhite = UIColor(red: 0.95, green: 0.95, blue: 0.93, alpha: 1.0)
        let deckDark = UIColor(red: 0.16, green: 0.21, blue: 0.26, alpha: 1.0)
        let windowGlow = UIColor(red: 0.98, green: 0.86, blue: 0.45, alpha: 1.0)

        switch spec.archetype {
        case .tugboat:
            let hull = box(w: 4.4, h: 2.0, l: 9.2, chamfer: 0.5, color: hullUIColor)
            hull.position.y = 0.8
            root.addChildNode(hull)

            let cabin = box(w: 3.1, h: 2.4, l: 3.6, chamfer: 0.2, color: accentUIColor)
            cabin.position = SCNVector3(0, 2.7, -0.6)
            root.addChildNode(cabin)

            let bridge = box(w: 2.7, h: 1.2, l: 2.4, chamfer: 0.15, color: deckDark, emission: windowGlow.withAlphaComponent(0.25))
            bridge.position = SCNVector3(0, 4.2, -0.8)
            root.addChildNode(bridge)

            let stack = cylinder(r: 0.55, h: 2.2, color: hullUIColor)
            stack.position = SCNVector3(0, 4.2, 1.4)
            root.addChildNode(stack)

        case .containerShip, .ultraContainer:
            let isGiant = spec.archetype == .ultraContainer
            let length: CGFloat = isGiant ? 26.0 : 17.5
            let width: CGFloat = isGiant ? 6.6 : 4.8

            let hull = box(w: width, h: 2.4, l: length, chamfer: 0.4, color: hullUIColor)
            hull.position.y = 1.0
            root.addChildNode(hull)

            let bridgeZ: Float = isGiant ? -3.0 : Float(length * 0.28)
            let tower = box(w: width * 0.84, h: 4.2, l: 2.8, chamfer: 0.15, color: cabinWhite)
            tower.position = SCNVector3(0, 3.8, bridgeZ)
            root.addChildNode(tower)

            // Colorful 3D stacked shipping containers!
            let containerPalette: [UIColor] = [
                UIColor(red: 0.88, green: 0.36, blue: 0.24, alpha: 1),
                UIColor(red: 0.86, green: 0.66, blue: 0.24, alpha: 1),
                UIColor(red: 0.20, green: 0.62, blue: 0.78, alpha: 1),
                UIColor(red: 0.24, green: 0.68, blue: 0.50, alpha: 1)
            ]
            let rows = isGiant ? 5 : 3
            for r in 0..<rows {
                for col in [-1, 1] {
                    let cColor = containerPalette[(r + (col > 0 ? 1 : 0)) % containerPalette.count]
                    let stackBox = box(w: width * 0.38, h: isGiant ? 2.5 : 1.9, l: 2.9, chamfer: 0.05, color: cColor)
                    let zPos = -Float(length * 0.34) + Float(r) * 3.3
                    if abs(zPos - bridgeZ) > 2.2 {
                        stackBox.position = SCNVector3(Float(col) * Float(width * 0.21), 2.9, zPos)
                        root.addChildNode(stackBox)
                    }
                }
            }

        case .ferry:
            for side in [-1.5, 1.5] as [Float] {
                let pontoon = box(w: 1.5, h: 1.5, l: 12.0, chamfer: 0.35, color: hullUIColor)
                pontoon.position = SCNVector3(side, 0.6, 0)
                root.addChildNode(pontoon)
            }
            let deck = box(w: 4.8, h: 1.8, l: 10.2, chamfer: 0.25, color: accentUIColor)
            deck.position = SCNVector3(0, 2.0, 0.2)
            root.addChildNode(deck)

            let upper = box(w: 3.8, h: 1.3, l: 6.4, chamfer: 0.2, color: cabinWhite)
            upper.position = SCNVector3(0, 3.3, -0.5)
            root.addChildNode(upper)

        case .cruiseShip:
            let hull = box(w: 5.8, h: 2.8, l: 23.0, chamfer: 0.5, color: hullUIColor)
            hull.position.y = 1.2
            root.addChildNode(hull)

            for tier in 0..<3 {
                let tierBox = box(
                    w: 5.2 - CGFloat(tier) * 0.45,
                    h: 1.4,
                    l: 18.5 - CGFloat(tier) * 2.2,
                    chamfer: 0.2,
                    color: cabinWhite,
                    emission: windowGlow.withAlphaComponent(0.14)
                )
                tierBox.position = SCNVector3(0, 3.1 + Float(tier) * 1.35, 0.4)
                root.addChildNode(tierBox)
            }
            let funnel = cylinder(r: 0.9, h: 2.6, color: accentUIColor)
            funnel.position = SCNVector3(0, 7.2, 2.2)
            funnel.eulerAngles.x = -0.2
            root.addChildNode(funnel)

        case .fishingBoat:
            let hull = box(w: 3.6, h: 1.6, l: 8.4, chamfer: 0.35, color: hullUIColor)
            hull.position.y = 0.7
            root.addChildNode(hull)

            let wheelhouse = box(w: 2.5, h: 2.1, l: 2.6, chamfer: 0.12, color: cabinWhite)
            wheelhouse.position = SCNVector3(0, 2.3, -1.2)
            root.addChildNode(wheelhouse)

            let mast = cylinder(r: 0.16, h: 4.8, color: accentUIColor)
            mast.position = SCNVector3(0, 3.4, 1.4)
            root.addChildNode(mast)

        case .sailboat, .voyagingCanoe:
            let isTwin = spec.archetype == .voyagingCanoe || spec.id.contains("catamaran")
            if isTwin {
                for sx in [-1.3, 1.3] as [Float] {
                    let hNode = box(w: 1.1, h: 1.2, l: 9.6, chamfer: 0.35, color: hullUIColor)
                    hNode.position = SCNVector3(sx, 0.5, 0)
                    root.addChildNode(hNode)
                }
                let platform = box(w: 3.6, h: 0.4, l: 5.4, chamfer: 0.1, color: accentUIColor)
                platform.position = SCNVector3(0, 1.2, 0)
                root.addChildNode(platform)
            } else {
                let hNode = box(w: 3.0, h: 1.5, l: 10.2, chamfer: 0.4, color: hullUIColor)
                hNode.position.y = 0.6
                root.addChildNode(hNode)
            }
            let mast = cylinder(r: 0.15, h: 8.2, color: cabinWhite)
            mast.position = SCNVector3(0, 4.8, -0.4)
            root.addChildNode(mast)

            let sailGeo = SCNPyramid(width: 0.35, height: 6.8, length: 4.6)
            sailGeo.materials = [makeMaterial(accentUIColor, roughness: 0.75)]
            let sail = SCNNode(geometry: sailGeo)
            sail.position = SCNVector3(0, 2.2, 0.9)
            root.addChildNode(sail)

        case .coastGuardCutter:
            let hull = box(w: 3.8, h: 1.9, l: 12.2, chamfer: 0.4, color: hullUIColor)
            hull.position.y = 0.8
            root.addChildNode(hull)

            let racingStripe = box(w: 3.92, h: 0.75, l: 4.2, chamfer: 0.05, color: accentUIColor)
            racingStripe.position = SCNVector3(0, 1.0, -2.6)
            root.addChildNode(racingStripe)

            let bridge = box(w: 2.9, h: 2.0, l: 4.0, chamfer: 0.18, color: cabinWhite)
            bridge.position = SCNVector3(0, 2.5, -0.5)
            root.addChildNode(bridge)

            let beacon = cylinder(r: 0.25, h: 0.6, color: accentUIColor, emission: accentUIColor)
            beacon.position = SCNVector3(0, 3.8, -0.5)
            root.addChildNode(beacon)

        case .tanker:
            let hull = box(w: 5.2, h: 2.3, l: 19.0, chamfer: 0.45, color: hullUIColor)
            hull.position.y = 0.95
            root.addChildNode(hull)

            let aftCastle = box(w: 4.2, h: 3.4, l: 3.2, chamfer: 0.15, color: cabinWhite)
            aftCastle.position = SCNVector3(0, 3.4, 6.8)
            root.addChildNode(aftCastle)

            for i in 0..<4 {
                let dome = SCNSphere(radius: 1.55)
                dome.materials = [makeMaterial(accentUIColor, roughness: 0.35, metalness: 0.25)]
                let domeNode = SCNNode(geometry: dome)
                domeNode.position = SCNVector3(0, 2.2, -5.8 + Float(i) * 3.3)
                root.addChildNode(domeNode)
            }

        case .icebreaker, .researchVessel:
            let hull = box(w: 5.0, h: 2.5, l: 15.6, chamfer: 0.55, color: hullUIColor)
            hull.position.y = 1.05
            root.addChildNode(hull)

            let superstructure = box(w: 4.0, h: 3.4, l: 5.8, chamfer: 0.2, color: accentUIColor)
            superstructure.position = SCNVector3(0, 3.5, -1.0)
            root.addChildNode(superstructure)

            let radome = SCNSphere(radius: 0.85)
            radome.materials = [makeMaterial(cabinWhite)]
            let radomeNode = SCNNode(geometry: radome)
            radomeNode.position = SCNVector3(0, 5.7, -1.0)
            root.addChildNode(radomeNode)

        case .submarine:
            let cigar = SCNCapsule(capRadius: 1.55, height: 12.5)
            cigar.materials = [makeMaterial(hullUIColor, roughness: 0.35, metalness: 0.2)]
            let hull = SCNNode(geometry: cigar)
            hull.eulerAngles.x = .pi / 2
            hull.position.y = 0.7
            root.addChildNode(hull)

            let sailTower = box(w: 1.3, h: 2.4, l: 2.8, chamfer: 0.35, color: hullUIColor)
            sailTower.position = SCNVector3(0, 2.2, -1.0)
            root.addChildNode(sailTower)

            let viewport = cylinder(r: 0.55, h: 0.3, color: windowGlow, emission: windowGlow)
            viewport.eulerAngles.x = .pi / 2
            viewport.position = SCNVector3(0, 0.9, -5.8)
            root.addChildNode(viewport)

        case .aircraftCarrier:
            let lowerHull = box(w: 6.0, h: 2.6, l: 24.5, chamfer: 0.3, color: hullUIColor)
            lowerHull.position.y = 1.1
            root.addChildNode(lowerHull)

            let flightDeck = box(w: 8.6, h: 0.55, l: 25.5, chamfer: 0.1, color: deckDark)
            flightDeck.position = SCNVector3(0, 2.6, 0)
            root.addChildNode(flightDeck)

            let runwayLine = box(w: 0.25, h: 0.08, l: 23.0, chamfer: 0, color: accentUIColor)
            runwayLine.position = SCNVector3(-1.1, 2.9, 0)
            runwayLine.eulerAngles.y = 0.08
            root.addChildNode(runwayLine)

            let islandTower = box(w: 1.8, h: 3.6, l: 4.4, chamfer: 0.12, color: hullUIColor)
            islandTower.position = SCNVector3(3.1, 4.4, 2.5)
            root.addChildNode(islandTower)

        case .ghostSchooner:
            let spectral = UIColor(red: 0.42, green: 0.88, blue: 0.98, alpha: 1.0)
            let hull = box(w: 3.4, h: 1.7, l: 11.5, chamfer: 0.4, color: spectral, emission: spectral.withAlphaComponent(0.55), transparency: 0.62)
            hull.position.y = 0.8
            root.addChildNode(hull)

            for zOff in [-2.2, 2.2] as [Float] {
                let sailGeo = SCNPyramid(width: 0.4, height: 6.5, length: 3.8)
                sailGeo.materials = [makeMaterial(spectral, emission: spectral.withAlphaComponent(0.45), transparency: 0.52)]
                let sNode = SCNNode(geometry: sailGeo)
                sNode.position = SCNVector3(0, 2.0, zOff)
                root.addChildNode(sNode)
            }

        case .shipwreck:
            let timber = PelorusTheme.uiColor(spec.hullColor)
            let gold = PelorusTheme.uiColor(spec.accentColor)
            let brokenHull = box(w: 3.8, h: 1.6, l: 9.8, chamfer: 0.3, color: timber)
            brokenHull.position = SCNVector3(0, 0.35, 0)
            brokenHull.eulerAngles = SCNVector3(0.14, 0.2, 0.32)
            root.addChildNode(brokenHull)

            let treasureChest = box(w: 1.6, h: 1.3, l: 1.6, chamfer: 0.15, color: gold, emission: gold.withAlphaComponent(0.65))
            treasureChest.position = SCNVector3(2.2, 0.65, -1.2)
            root.addChildNode(treasureChest)
        }

        root.scale = SCNVector3(scale, scale, scale)
        return root
    }

    /// Builds stylized 3D marine wildlife (whales, calves, dolphins, sea turtles, sharks, penguins).
    public static func makeWildlifeNode(for species: WildlifeSpecies) -> SCNNode {
        let root = SCNNode()
        switch species {
        case .humpbackMother, .humpbackCalf:
            let sc: CGFloat = species == .humpbackMother ? 1.0 : 0.55
            let slate = UIColor(red: 0.16, green: 0.28, blue: 0.40, alpha: 1.0)
            let bodyGeo = SCNCapsule(capRadius: 1.7 * sc, height: 9.5 * sc)
            bodyGeo.materials = [makeMaterial(slate, roughness: 0.35)]
            let body = SCNNode(geometry: bodyGeo)
            body.eulerAngles.x = .pi / 2
            body.position.y = Float(0.3 * sc)
            root.addChildNode(body)

            let fluke = box(w: 4.4 * sc, h: 0.35 * sc, l: 1.6 * sc, chamfer: 0.15, color: slate)
            fluke.position = SCNVector3(0, Float(0.5 * sc), Float(4.6 * sc))
            root.addChildNode(fluke)

        case .spinnerDolphins:
            let blueGrey = UIColor(red: 0.34, green: 0.58, blue: 0.76, alpha: 1.0)
            for offset in [SCNVector3(-1.8, 0.8, 0), SCNVector3(1.6, 1.2, 1.4), SCNVector3(0, 0.6, -1.8)] {
                let dGeo = SCNCapsule(capRadius: 0.55, height: 3.2)
                dGeo.materials = [makeMaterial(blueGrey, roughness: 0.3)]
                let dNode = SCNNode(geometry: dGeo)
                dNode.eulerAngles.x = .pi / 2 - 0.25
                dNode.position = offset
                root.addChildNode(dNode)
            }

        case .greenSeaTurtle:
            let shellColor = UIColor(red: 0.22, green: 0.54, blue: 0.36, alpha: 1.0)
            let shell = SCNSphere(radius: 1.5)
            shell.materials = [makeMaterial(shellColor)]
            let sNode = SCNNode(geometry: shell)
            sNode.scale = SCNVector3(1.0, 0.38, 1.25)
            sNode.position.y = 0.35
            root.addChildNode(sNode)

        case .baskingShark:
            let sharkGrey = UIColor(red: 0.36, green: 0.44, blue: 0.50, alpha: 1.0)
            let finGeo = SCNPyramid(width: 0.45, height: 2.1, length: 1.8)
            finGeo.materials = [makeMaterial(sharkGrey)]
            let fin = SCNNode(geometry: finGeo)
            fin.position.y = 0.2
            root.addChildNode(fin)

        case .emperorPenguins:
            let tux = UIColor(red: 0.12, green: 0.15, blue: 0.20, alpha: 1.0)
            let floe = cylinder(r: 2.6, h: 0.5, color: UIColor(red: 0.90, green: 0.96, blue: 1.0, alpha: 1.0))
            floe.position.y = 0.15
            root.addChildNode(floe)
            for px in [-0.9, 0.8] as [Float] {
                let p = cylinder(r: 0.42, h: 1.5, color: tux)
                p.position = SCNVector3(px, 1.1, 0)
                root.addChildNode(p)
            }
        }
        return root
    }

    /// Builds a terraced Monument-Valley-inspired island or tabular Antarctic iceberg.
    public static func makeIslandNode(_ island: IslandLandmass, primary: RGBColorTriplet, accent: RGBColorTriplet) -> SCNNode {
        let root = SCNNode()
        root.position = SCNVector3(Float(island.center.x), 0, Float(island.center.z))

        let r = CGFloat(island.radiusMeters)
        let h = CGFloat(island.elevationMeters)
        let sandOrIce = island.isIceberg
            ? UIColor(red: 0.78, green: 0.90, blue: 0.98, alpha: 1.0)
            : PelorusTheme.uiColor(accent)
        let topColor = PelorusTheme.uiColor(primary)

        let beach = SCNCylinder(radius: r, height: 2.4)
        beach.radialSegmentCount = island.isIceberg ? 7 : 11
        beach.materials = [makeMaterial(sandOrIce, roughness: 0.8)]
        let beachNode = SCNNode(geometry: beach)
        beachNode.position.y = 0.9
        root.addChildNode(beachNode)

        let midTerrace = SCNCylinder(radius: r * 0.76, height: h * 0.55)
        midTerrace.radialSegmentCount = island.isIceberg ? 6 : 9
        midTerrace.materials = [makeMaterial(topColor, roughness: 0.72)]
        let midNode = SCNNode(geometry: midTerrace)
        midNode.position.y = Float(1.8 + h * 0.27)
        root.addChildNode(midNode)

        let crownGeo: SCNGeometry = island.isIceberg
            ? SCNBox(width: r * 0.65, height: h * 0.45, length: r * 0.55, chamferRadius: 1.2)
            : SCNCone(topRadius: r * 0.18, bottomRadius: r * 0.52, height: h * 0.55)
        crownGeo.materials = [makeMaterial(topColor, roughness: 0.68)]
        let crownNode = SCNNode(geometry: crownGeo)
        crownNode.position.y = Float(2.0 + h * 0.68)
        root.addChildNode(crownNode)

        // Self-illuminated white breaking surf foam ring so rocks & shoals stay readable even at night!
        let surfFoam = SCNTorus(ringRadius: r + 2.6, pipeRadius: 0.85)
        let foamMat = SCNMaterial()
        foamMat.lightingModel = .constant
        foamMat.diffuse.contents = UIColor(white: 0.98, alpha: 0.80)
        surfFoam.materials = [foamMat]
        let foamNode = SCNNode(geometry: surfFoam)
        foamNode.position.y = 0.18
        root.addChildNode(foamNode)

        return root
    }

    /// Builds a 3D universal geometric shape emblem (● Sphere/Disc, ▲ Pyramid, ■ Cube, ✚ 3D Cross)
    /// for pre-literate 5-year-olds and colorblind triple-redundancy.
    public static func makeGeometricEmblemNode(for category: DockCategory, scale: CGFloat = 1.0) -> SCNNode {
        let holder = SCNNode()
        let color = PelorusTheme.uiColor(for: category)
        let mat = SCNMaterial()
        mat.lightingModel = .constant
        mat.diffuse.contents = color

        switch category {
        case .passenger:
            let disc = SCNCylinder(radius: 2.6 * scale, height: 1.3 * scale)
            disc.materials = [mat]
            let n = SCNNode(geometry: disc)
            n.eulerAngles.x = .pi / 2
            holder.addChildNode(n)
        case .cargo:
            let pyramid = SCNPyramid(width: 4.8 * scale, height: 4.4 * scale, length: 4.8 * scale)
            pyramid.materials = [mat]
            let n = SCNNode(geometry: pyramid)
            n.position.y = -Float(2.0 * scale)
            holder.addChildNode(n)
        case .research:
            let cube = SCNBox(width: 4.2 * scale, height: 4.2 * scale, length: 4.2 * scale, chamferRadius: 0.5 * scale)
            cube.materials = [mat]
            holder.addChildNode( SCNNode(geometry: cube) )
        case .service:
            let armA = SCNBox(width: 5.2 * scale, height: 1.6 * scale, length: 1.6 * scale, chamferRadius: 0.2 * scale)
            let armB = SCNBox(width: 1.6 * scale, height: 5.2 * scale, length: 1.6 * scale, chamferRadius: 0.2 * scale)
            armA.materials = [mat]
            armB.materials = [mat]
            holder.addChildNode(SCNNode(geometry: armA))
            holder.addChildNode(SCNNode(geometry: armB))
        }
        return holder
    }

    /// Builds a warm wooden-and-stone harbor pier topped with a glowing mooring ring and 3D geometric emblem beacon.
    public static func makeDockNode(_ dock: HarborDock) -> SCNNode {
        let root = SCNNode()
        root.name = "dock_\(dock.id)"
        root.position = SCNVector3(Float(dock.position.x), 0, Float(dock.position.z))

        let catColor = PelorusTheme.uiColor(for: dock.category)
        let timberColor = UIColor(red: 0.36, green: 0.27, blue: 0.20, alpha: 1.0)
        let pier = box(w: 16.5, h: 2.0, l: 23.0, chamfer: 0.5, color: timberColor)
        pier.position.y = 0.9
        root.addChildNode(pier)

        // Welcoming water mooring ring
        let ringGeo = SCNTorus(ringRadius: 12.2, pipeRadius: 0.85)
        let ringMat = SCNMaterial()
        ringMat.lightingModel = .constant
        ringMat.diffuse.contents = catColor.withAlphaComponent(0.88)
        ringGeo.materials = [ringMat]
        let ring = SCNNode(geometry: ringGeo)
        ring.name = "dock_ring_\(dock.id)"
        ring.position = SCNVector3(0, 0.45, 11.5)
        root.addChildNode(ring)

        // Wooden bollard mast + floating 3D geometric emblem (● / ▲ / ■ / ✚)
        let mast = cylinder(r: 0.75, h: 8.5, color: UIColor(red: 0.94, green: 0.92, blue: 0.86, alpha: 1.0))
        mast.position = SCNVector3(0, 5.2, -5.0)
        root.addChildNode(mast)

        let emblem = makeGeometricEmblemNode(for: dock.category, scale: 1.15)
        emblem.position = SCNVector3(0, 11.4, -5.0)
        root.addChildNode(emblem)

        return root
    }

    /// Builds a classic lighthouse with a rotating volumetric-style light cone sweeping across the harbor.
    public static func makeLighthouseNode(_ beacon: LighthouseBeacon) -> (root: SCNNode, rotatingHead: SCNNode) {
        let root = SCNNode()
        root.position = SCNVector3(Float(beacon.position.x), 0, Float(beacon.position.z))
        let h = CGFloat(beacon.towerHeightMeters)

        let towerGeo = SCNCone(topRadius: 2.1, bottomRadius: 4.2, height: h)
        towerGeo.materials = [makeMaterial(UIColor(red: 0.96, green: 0.95, blue: 0.92, alpha: 1.0))]
        let tower = SCNNode(geometry: towerGeo)
        tower.position.y = Float(h * 0.5)
        root.addChildNode(tower)

        let redBand = cylinder(r: 3.2, h: h * 0.22, color: UIColor(red: 0.88, green: 0.28, blue: 0.20, alpha: 1.0))
        redBand.position.y = Float(h * 0.62)
        root.addChildNode(redBand)

        let head = SCNNode()
        head.position.y = Float(h + 1.4)

        let lantern = cylinder(
            r: 1.8,
            h: 2.6,
            color: UIColor(red: 1.0, green: 0.94, blue: 0.68, alpha: 1.0),
            emission: UIColor(red: 1.0, green: 0.90, blue: 0.50, alpha: 1.0)
        )
        head.addChildNode(lantern)

        // Sweeping light cone visible across night/sunset/fog water
        let beamCone = SCNCone(topRadius: 0.4, bottomRadius: 16.0, height: 115.0)
        let beamMat = SCNMaterial()
        beamMat.lightingModel = .constant
        beamMat.diffuse.contents = UIColor(red: 1.0, green: 0.94, blue: 0.68, alpha: 0.14)
        beamMat.isDoubleSided = true
        beamMat.writesToDepthBuffer = false
        beamCone.materials = [beamMat]

        let beamNode = SCNNode(geometry: beamCone)
        beamNode.eulerAngles.x = -.pi / 2 - 0.12
        beamNode.position = SCNVector3(0, -4.0, -56.0)
        head.addChildNode(beamNode)

        root.addChildNode(head)
        return (root, head)
    }
}
