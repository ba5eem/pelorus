import SwiftUI
import SceneKit
import PelorusCore
#if canImport(ARKit)
import ARKit
#endif

/// Seamless three-perspective harbor viewport: Classic 3D Touch, Observation Tower 360°, and Tabletop AR.
public struct HarborViewport: View {
    @ObservedObject var model: PelorusAppModel

    public init(model: PelorusAppModel) {
        self.model = model
    }

    public var body: some View {
        ZStack {
            switch model.perspective {
            case .classic:
                ClassicOrTowerSCNView(model: model, isObservationTower: false)
                    .ignoresSafeArea()
            case .observationTower:
                ClassicOrTowerSCNView(model: model, isObservationTower: true)
                    .ignoresSafeArea()
            case .tabletopAR:
                TabletopARContainerView(model: model)
                    .ignoresSafeArea()
            }
        }
    }
}

// MARK: - Classic Isometric Orbit & Observation Tower 360° View

private struct ClassicOrTowerSCNView: UIViewRepresentable {
    @ObservedObject var model: PelorusAppModel
    let isObservationTower: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(model: model)
    }

    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.scene = context.coordinator.controller.scene
        scnView.antialiasingMode = .multisampling4X
        scnView.preferredFramesPerSecond = 60
        scnView.isPlaying = true
        scnView.allowsCameraControl = true
        scnView.defaultCameraController.interactionMode = isObservationTower ? .fly : .orbitTurntable
        scnView.defaultCameraController.minimumVerticalAngle = isObservationTower ? -35 : 14
        scnView.defaultCameraController.maximumVerticalAngle = isObservationTower ? 25 : 78

        let camNode = SCNNode()
        let cam = SCNCamera()
        cam.fieldOfView = isObservationTower ? 62 : 46
        cam.zNear = 1.0
        cam.zFar = 1200.0
        camNode.camera = cam
        context.coordinator.cameraNode = camNode
        context.coordinator.controller.scene.rootNode.addChildNode(camNode)
        scnView.pointOfView = camNode

        context.coordinator.applyCameraPreset(isTower: isObservationTower)

        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        scnView.addGestureRecognizer(tap)
        context.coordinator.scnView = scnView
        return scnView
    }

    func updateUIView(_ scnView: SCNView, context: Context) {
        context.coordinator.model = model
        if context.coordinator.lastTowerMode != isObservationTower {
            context.coordinator.applyCameraPreset(isTower: isObservationTower)
        }
        context.coordinator.controller.worldRootNode.scale = SCNVector3(1, 1, 1)
        context.coordinator.controller.worldRootNode.position = SCNVector3Zero
        context.coordinator.controller.syncWithModel(model, isARTabletop: false)
    }

    @MainActor
    final class Coordinator: NSObject {
        var model: PelorusAppModel
        let controller = HarborSceneController()
        weak var scnView: SCNView?
        var cameraNode: SCNNode?
        var lastTowerMode: Bool?

        init(model: PelorusAppModel) {
            self.model = model
        }

        func applyCameraPreset(isTower: Bool) {
            lastTowerMode = isTower
            guard let camNode = cameraNode else { return }
            if isTower {
                // Perched atop the harbor control tower overlooking incoming channels
                camNode.position = SCNVector3(0, 44, -145)
                camNode.look(at: SCNVector3(0, 6, 95))
            } else {
                // Monument-Valley / Townscaper elevated diorama angle
                camNode.position = SCNVector3(0, 195, 295)
                camNode.look(at: SCNVector3(0, 0, 10))
            }
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = scnView else { return }
            let pt = gesture.location(in: view)
            let hits = view.hitTest(pt, options: [.boundingBoxOnly: false])
            controller.dispatchTapHits(hits, to: model)
        }
    }
}

// MARK: - Living-Room Tabletop AR Miniature World (`ARKit` + `ARSCNView`)

private struct TabletopARContainerView: View {
    @ObservedObject var model: PelorusAppModel
    @State private var arPlaced: Bool = false

    var body: some View {
        #if canImport(ARKit)
        if ARWorldTrackingConfiguration.isSupported {
            ZStack(alignment: .top) {
                TabletopARSCNView(model: model, arPlaced: $arPlaced)
                    .ignoresSafeArea()

                if !arPlaced {
                    Text("Point at your floor or coffee table, or tap anywhere to place the miniature harbor")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(PelorusTheme.warmSand)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(.top, 92)
                }
            }
        } else {
            ZStack {
                ClassicOrTowerSCNView(model: model, isObservationTower: false)
                VStack {
                    Text("ARKit camera requires a physical iPhone or iPad — showing Classic 3D Diorama in Simulator")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(PelorusTheme.warmSand)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(PelorusTheme.panelGlass, in: Capsule())
                        .padding(.top, 92)
                    Spacer()
                }
            }
        }
        #else
        ClassicOrTowerSCNView(model: model, isObservationTower: false)
        #endif
    }
}

#if canImport(ARKit)
private struct TabletopARSCNView: UIViewRepresentable {
    @ObservedObject var model: PelorusAppModel
    @Binding var arPlaced: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(model: model, arPlaced: $arPlaced)
    }

    func makeUIView(context: Context) -> ARSCNView {
        let arView = ARSCNView()
        arView.delegate = context.coordinator
        arView.scene = context.coordinator.controller.scene
        arView.automaticallyUpdatesLighting = true
        arView.preferredFramesPerSecond = 60

        // Miniature coffee-table scale: 520m harbor becomes ~1.05m wide!
        let tableScale: Float = 0.0020
        context.coordinator.controller.worldRootNode.scale = SCNVector3(tableScale, tableScale, tableScale)
        // Default initial placement 1.1m in front and 0.45m below eye level immediately so it works even before plane lock
        context.coordinator.controller.worldRootNode.position = SCNVector3(0, -0.45, -1.15)

        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        arView.session.run(config, options: [.resetTracking, .removeExistingAnchors])

        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        arView.addGestureRecognizer(tap)

        let pinch = UIPinchGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePinch(_:)))
        arView.addGestureRecognizer(pinch)

        context.coordinator.arView = arView
        return arView
    }

    func updateUIView(_ arView: ARSCNView, context: Context) {
        context.coordinator.model = model
        context.coordinator.controller.syncWithModel(model, isARTabletop: true)
    }

    static func dismantleUIView(_ arView: ARSCNView, coordinator: Coordinator) {
        arView.session.pause()
    }

    @MainActor
    final class Coordinator: NSObject, ARSCNViewDelegate {
        var model: PelorusAppModel
        @Binding var arPlaced: Bool
        let controller = HarborSceneController()
        weak var arView: ARSCNView?
        private var currentScale: Float = 0.0020
        private var anchoredOnce = false

        init(model: PelorusAppModel, arPlaced: Binding<Bool>) {
            self.model = model
            self._arPlaced = arPlaced
        }

        nonisolated func renderer(_ renderer: SCNSceneRenderer, didAdd node: SCNNode, for anchor: ARAnchor) {
            guard anchor is ARPlaneAnchor else { return }
            let worldTransform = anchor.transform
            let wx = worldTransform.columns.3.x
            let wy = worldTransform.columns.3.y
            let wz = worldTransform.columns.3.z
            Task { @MainActor in
                guard !self.anchoredOnce else { return }
                self.anchoredOnce = true
                self.controller.worldRootNode.position = SCNVector3(wx, wy, wz)
                self.arPlaced = true
            }
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = arView else { return }
            let pt = gesture.location(in: view)

            // First check if player tapped a ship, animal, or dock inside the miniature diorama
            let sceneHits = view.hitTest(pt, options: [.boundingBoxOnly: false])
            if !sceneHits.isEmpty {
                controller.dispatchTapHits(sceneHits, to: model)
                return
            }

            // Otherwise reposition miniature harbor onto tapped horizontal floor/table surface
            if let query = view.raycastQuery(from: pt, allowing: .estimatedPlane, alignment: .horizontal),
               let first = view.session.raycast(query).first {
                let col = first.worldTransform.columns.3
                controller.worldRootNode.position = SCNVector3(col.x, col.y, col.z)
                anchoredOnce = true
                arPlaced = true
            }
        }

        @objc func handlePinch(_ gesture: UIPinchGestureRecognizer) {
            guard gesture.state == .changed else { return }
            let next = max(0.0008, min(0.0065, currentScale * Float(gesture.scale)))
            currentScale = next
            controller.worldRootNode.scale = SCNVector3(next, next, next)
            gesture.scale = 1.0
        }
    }
}
#endif
