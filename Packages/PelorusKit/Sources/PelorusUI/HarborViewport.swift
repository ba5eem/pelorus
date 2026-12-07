import SwiftUI
import SceneKit
import PelorusCore
#if canImport(ARKit)
import ARKit
#endif

/// Seamless three-perspective harbor viewport: Harbor Diorama, Lighthouse Watch, and Seated Tabletop AR.
public struct HarborViewport: View {
    @ObservedObject var model: PelorusAppModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(model: PelorusAppModel) {
        self.model = model
    }

    public var body: some View {
        ZStack {
            switch model.perspective {
            case .classic:
                DioramaOrLighthouseSCNView(
                    model: model,
                    isObservationTower: false,
                    reduceMotion: reduceMotion
                )
                .ignoresSafeArea()
            case .observationTower:
                DioramaOrLighthouseSCNView(
                    model: model,
                    isObservationTower: true,
                    reduceMotion: reduceMotion
                )
                .ignoresSafeArea()
            case .tabletopAR:
                TabletopARContainerView(model: model, reduceMotion: reduceMotion)
                    .ignoresSafeArea()
            }
        }
    }
}

// MARK: - Harbor Diorama & Lighthouse Watch 3D Touch Canvas

private struct DioramaOrLighthouseSCNView: UIViewRepresentable {
    @ObservedObject var model: PelorusAppModel
    let isObservationTower: Bool
    let reduceMotion: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(model: model)
    }

    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.scene = context.coordinator.controller.scene
        scnView.antialiasingMode = ProcessInfo.processInfo.isLowPowerModeEnabled ? .multisampling2X : .multisampling4X
        scnView.preferredFramesPerSecond = ProcessInfo.processInfo.isLowPowerModeEnabled ? 30 : 60
        scnView.isPlaying = true
        scnView.allowsCameraControl = false // Custom conflict-free wake-drag + two-finger pinch/orbit!

        let camNode = SCNNode()
        let cam = SCNCamera()
        cam.fieldOfView = isObservationTower ? 60 : 45
        cam.zNear = 1.0
        cam.zFar = 1300.0
        camNode.camera = cam
        context.coordinator.cameraNode = camNode
        context.coordinator.controller.scene.rootNode.addChildNode(camNode)
        scnView.pointOfView = camNode

        context.coordinator.applyCameraPreset(isTower: isObservationTower)

        // 1. Direct Capacitive Wake-Painting & Tug-Slinging Pan Gesture (1 finger)
        let wakePan = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleWakeOrOrbitPan(_:)))
        wakePan.maximumNumberOfTouches = 2
        scnView.addGestureRecognizer(wakePan)

        // 2. Double-Tap Half-Ahead COLREGs Yield Horn (··)
        let doubleTap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        scnView.addGestureRecognizer(doubleTap)

        // 3. Single-Tap Greet / Spot Wildlife / Two-Tap Pier Routing / Water Ripple
        let singleTap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleSingleTap(_:)))
        singleTap.numberOfTapsRequired = 1
        ctxAllowQuickSingleTapWithDoubleTap(singleTap: singleTap, doubleTap: doubleTap)
        scnView.addGestureRecognizer(singleTap)

        // 4. Two-Finger Smooth Tilt-Shift Pinch Zoom
        let pinch = UIPinchGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePinchZoom(_:)))
        scnView.addGestureRecognizer(pinch)

        context.coordinator.scnView = scnView
        return scnView
    }

    private func ctxAllowQuickSingleTapWithDoubleTap(singleTap: UITapGestureRecognizer, doubleTap: UITapGestureRecognizer) {
        // Keep single-tap water/horn response snappy (<16ms) without sluggish 300ms failure delay;
        // double-tap fires cleanly as the second tap lands on a ship!
        _ = (singleTap, doubleTap)
    }

    func updateUIView(_ scnView: SCNView, context: Context) {
        context.coordinator.model = model
        scnView.preferredFramesPerSecond = model.isPaused
            ? 30
            : (ProcessInfo.processInfo.isLowPowerModeEnabled ? 30 : 60)

        if context.coordinator.lastTowerMode != isObservationTower {
            context.coordinator.applyCameraPreset(isTower: isObservationTower)
        }
        context.coordinator.controller.worldRootNode.scale = SCNVector3(1, 1, 1)
        context.coordinator.controller.worldRootNode.position = SCNVector3Zero
        context.coordinator.controller.syncWithModel(model, isARTabletop: false, reduceMotion: reduceMotion)
    }

    @MainActor
    final class Coordinator: NSObject {
        var model: PelorusAppModel
        let controller = HarborSceneController()
        weak var scnView: SCNView?
        var cameraNode: SCNNode?
        var lastTowerMode: Bool?

        private var isDrawingWake: Bool = false
        private var cameraYawRadians: Float = 0.0
        private var cameraDistance: Float = 365.0
        private var cameraElevationRadians: Float = 0.62

        init(model: PelorusAppModel) {
            self.model = model
        }

        func applyCameraPreset(isTower: Bool) {
            lastTowerMode = isTower
            if isTower {
                cameraYawRadians = 0.0
                cameraDistance = 160.0
                cameraElevationRadians = 0.26
            } else {
                // Elevated tilt-shift coastal diorama angle framed for one-handed portrait & iPad
                cameraYawRadians = 0.0
                cameraDistance = 365.0
                cameraElevationRadians = 0.60
            }
            updateCameraTransform(isTower: isTower)
        }

        private func updateCameraTransform(isTower: Bool) {
            guard let camNode = cameraNode else { return }
            if isTower {
                camNode.position = SCNVector3(sin(cameraYawRadians) * 28.0, 46.0, -142.0)
                camNode.look(at: SCNVector3(sin(cameraYawRadians) * 95.0, 6.0, 95.0))
            } else {
                let horiz = cos(cameraElevationRadians) * cameraDistance
                let y = sin(cameraElevationRadians) * cameraDistance
                let x = sin(cameraYawRadians) * horiz
                let z = cos(cameraYawRadians) * horiz + 14.0
                camNode.position = SCNVector3(x, y, z)
                camNode.look(at: SCNVector3(0, 0, 14.0))
            }
        }

        @objc func handleSingleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = scnView else { return }
            let pt = gesture.location(in: view)
            controller.dispatchSingleTap(at: pt, in: view, to: model)
        }

        @objc func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = scnView else { return }
            let pt = gesture.location(in: view)
            if let ship = controller.nearestRoutableVessel(near: pt, in: view, model: model, maxHaloPoints: 58.0) {
                model.handleDoubleTappedVessel(ship.id)
            }
        }

        @objc func handleWakeOrOrbitPan(_ gesture: UIPanGestureRecognizer) {
            guard let view = scnView else { return }
            let pt = gesture.location(in: view)

            switch gesture.state {
            case .began:
                // Single-finger near any ship (56pt halo!) begins direct capacitive wake-painting or tug-slinging!
                if gesture.numberOfTouches == 1,
                   let ship = controller.nearestRoutableVessel(near: pt, in: view, model: model, maxHaloPoints: 56.0) {
                    isDrawingWake = true
                    let startWater = controller.unprojectTouchToOceanPlane(pt, in: view) ?? ship.position
                    model.beginWakeOrTowDrag(fromVesselId: ship.id, startPoint: startWater)
                } else {
                    isDrawingWake = false
                }

            case .changed:
                if isDrawingWake {
                    guard let waterPt = controller.unprojectTouchToOceanPlane(pt, in: view) else { return }
                    let hoveredDock = controller.nearestDock(near: pt, in: view, model: model, maxSnapPoints: 50.0)
                    let hoveredVessel = controller.nearestRoutableVessel(near: pt, in: view, model: model, maxHaloPoints: 48.0)
                    model.updateWakeOrTowDrag(
                        currentPoint: waterPt,
                        hoveredDockId: hoveredDock?.id,
                        hoveredTargetVesselId: hoveredVessel?.id
                    )
                } else {
                    // Gentle turntable camera orbit when dragging open backdrop or with two fingers
                    let delta = gesture.translation(in: view)
                    gesture.setTranslation(.zero, in: view)
                    cameraYawRadians -= Float(delta.x) * 0.0055
                    cameraElevationRadians = max(0.32, min(1.18, cameraElevationRadians + Float(delta.y) * 0.0035))
                    updateCameraTransform(isTower: lastTowerMode ?? false)
                }

            case .ended, .cancelled, .failed:
                if isDrawingWake {
                    let finalDock = controller.nearestDock(near: pt, in: view, model: model, maxSnapPoints: 52.0)
                    let finalShip = controller.nearestRoutableVessel(near: pt, in: view, model: model, maxHaloPoints: 50.0)
                    model.finishWakeOrTowDrag(
                        finalDockId: finalDock?.id,
                        finalTowTargetVesselId: finalShip?.id
                    )
                    isDrawingWake = false
                }

            default:
                break
            }
        }

        @objc func handlePinchZoom(_ gesture: UIPinchGestureRecognizer) {
            guard gesture.state == .changed else { return }
            let factor = Float(1.0 / max(0.5, min(2.0, gesture.scale)))
            cameraDistance = max(175.0, min(520.0, cameraDistance * factor))
            gesture.scale = 1.0
            updateCameraTransform(isTower: lastTowerMode ?? false)
        }
    }
}

// MARK: - Low-Fatigue Seated Tabletop AR Miniature Diorama (`0.45m` Tray + Turntable Rotation)

private struct TabletopARContainerView: View {
    @ObservedObject var model: PelorusAppModel
    let reduceMotion: Bool
    @State private var arPlaced: Bool = false

    var body: some View {
        #if canImport(ARKit)
        if ARWorldTrackingConfiguration.isSupported {
            ZStack(alignment: .top) {
                TabletopARSCNView(model: model, arPlaced: $arPlaced, reduceMotion: reduceMotion)
                    .ignoresSafeArea()

                if !arPlaced {
                    HStack(spacing: 8) {
                        Image(systemName: "arkit")
                            .foregroundStyle(PelorusTheme.signalBrass)
                        Text("Seated Tabletop AR · Tap your coffee table or twist with 2 fingers")
                            .font(.system(.caption, design: .rounded).weight(.semibold))
                            .foregroundStyle(PelorusTheme.warmSand)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(PelorusTheme.panelGlass, in: Capsule())
                    .padding(.top, 76)
                }
            }
        } else {
            ZStack(alignment: .top) {
                DioramaOrLighthouseSCNView(model: model, isObservationTower: false, reduceMotion: reduceMotion)
                HStack(spacing: 6) {
                    Image(systemName: "ipad.and.iphone")
                        .foregroundStyle(PelorusTheme.signalBrass)
                    Text("Simulator Preview · Seated Tabletop AR activates camera on physical iPhone/iPad")
                        .font(.system(.caption2, design: .rounded).weight(.semibold))
                        .foregroundStyle(PelorusTheme.warmSand)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(PelorusTheme.panelGlass, in: Capsule())
                .padding(.top, 76)
            }
        }
        #else
        DioramaOrLighthouseSCNView(model: model, isObservationTower: false, reduceMotion: reduceMotion)
        #endif
    }
}

#if canImport(ARKit)
private struct TabletopARSCNView: UIViewRepresentable {
    @ObservedObject var model: PelorusAppModel
    @Binding var arPlaced: Bool
    let reduceMotion: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(model: model, arPlaced: $arPlaced)
    }

    func makeUIView(context: Context) -> ARSCNView {
        let arView = ARSCNView()
        arView.delegate = context.coordinator
        arView.scene = context.coordinator.controller.scene
        arView.automaticallyUpdatesLighting = true
        arView.preferredFramesPerSecond = ProcessInfo.processInfo.isLowPowerModeEnabled ? 30 : 60

        // Compact 0.45m × 0.45m coffee-table scale so seated players never suffer "gorilla arm"!
        let tableScale: Float = 0.00105
        context.coordinator.controller.worldRootNode.scale = SCNVector3(tableScale, tableScale, tableScale)
        context.coordinator.controller.worldRootNode.position = SCNVector3(0, -0.32, -0.62)

        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        arView.session.run(config, options: [.resetTracking, .removeExistingAnchors])

        let pan = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleWakePan(_:)))
        pan.maximumNumberOfTouches = 1
        arView.addGestureRecognizer(pan)

        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        arView.addGestureRecognizer(tap)

        let pinch = UIPinchGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePinch(_:)))
        arView.addGestureRecognizer(pinch)

        // Two-finger turntable rotation so players NEVER need to stand up and walk around their table!
        let rotate = UIRotationGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTurntableRotate(_:)))
        arView.addGestureRecognizer(rotate)

        context.coordinator.arView = arView
        return arView
    }

    func updateUIView(_ arView: ARSCNView, context: Context) {
        context.coordinator.model = model
        context.coordinator.controller.syncWithModel(model, isARTabletop: true, reduceMotion: reduceMotion)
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
        private var currentScale: Float = 0.00105
        private var currentYaw: Float = 0.0
        private var anchoredOnce = false
        private var isDrawingWake = false

        init(model: PelorusAppModel, arPlaced: Binding<Bool>) {
            self.model = model
            self._arPlaced = arPlaced
        }

        nonisolated func renderer(_ renderer: SCNSceneRenderer, didAdd node: SCNNode, for anchor: ARAnchor) {
            guard anchor is ARPlaneAnchor else { return }
            let col = anchor.transform.columns.3
            Task { @MainActor in
                guard !self.anchoredOnce else { return }
                self.anchoredOnce = true
                self.controller.worldRootNode.position = SCNVector3(col.x, col.y, col.z)
                self.arPlaced = true
            }
        }

        @objc func handleWakePan(_ gesture: UIPanGestureRecognizer) {
            guard let view = arView else { return }
            let pt = gesture.location(in: view)
            switch gesture.state {
            case .began:
                if let ship = controller.nearestRoutableVessel(near: pt, in: view, model: model, maxHaloPoints: 56.0) {
                    isDrawingWake = true
                    let startWater = controller.unprojectTouchToOceanPlane(pt, in: view) ?? ship.position
                    model.beginWakeOrTowDrag(fromVesselId: ship.id, startPoint: startWater)
                } else {
                    isDrawingWake = false
                }
            case .changed:
                guard isDrawingWake,
                      let waterPt = controller.unprojectTouchToOceanPlane(pt, in: view) else { return }
                let dock = controller.nearestDock(near: pt, in: view, model: model, maxSnapPoints: 50.0)
                let ship = controller.nearestRoutableVessel(near: pt, in: view, model: model, maxHaloPoints: 48.0)
                model.updateWakeOrTowDrag(currentPoint: waterPt, hoveredDockId: dock?.id, hoveredTargetVesselId: ship?.id)
            case .ended, .cancelled, .failed:
                if isDrawingWake {
                    let dock = controller.nearestDock(near: pt, in: view, model: model, maxSnapPoints: 52.0)
                    let ship = controller.nearestRoutableVessel(near: pt, in: view, model: model, maxHaloPoints: 50.0)
                    model.finishWakeOrTowDrag(finalDockId: dock?.id, finalTowTargetVesselId: ship?.id)
                    isDrawingWake = false
                }
            default:
                break
            }
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = arView else { return }
            let pt = gesture.location(in: view)
            if controller.nearestRoutableVessel(near: pt, in: view, model: model, maxHaloPoints: 50.0) != nil ||
               controller.nearestDock(near: pt, in: view, model: model, maxSnapPoints: 46.0) != nil {
                controller.dispatchSingleTap(at: pt, in: view, to: model)
                return
            }

            if let query = view.raycastQuery(from: pt, allowing: .estimatedPlane, alignment: .horizontal),
               let first = view.session.raycast(query).first {
                let col = first.worldTransform.columns.3
                controller.worldRootNode.position = SCNVector3(col.x, col.y, col.z)
                anchoredOnce = true
                arPlaced = true
            } else {
                controller.dispatchSingleTap(at: pt, in: view, to: model)
            }
        }

        @objc func handlePinch(_ gesture: UIPinchGestureRecognizer) {
            guard gesture.state == .changed else { return }
            let next = max(0.0005, min(0.0038, currentScale * Float(gesture.scale)))
            currentScale = next
            controller.worldRootNode.scale = SCNVector3(next, next, next)
            gesture.scale = 1.0
        }

        @objc func handleTurntableRotate(_ gesture: UIRotationGestureRecognizer) {
            guard gesture.state == .changed else { return }
            currentYaw -= Float(gesture.rotation)
            controller.worldRootNode.eulerAngles.y = currentYaw
            gesture.rotation = 0
        }
    }
}
#endif
