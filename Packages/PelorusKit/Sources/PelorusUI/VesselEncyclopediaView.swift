import SwiftUI
import SceneKit
import PelorusCore

public struct VesselEncyclopediaView: View {
    @ObservedObject var model: PelorusAppModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedSpec: VesselSpec = VesselCatalog.all[0]
    @State private var filterRarity: VesselRarity?

    public init(model: PelorusAppModel) {
        self.model = model
    }

    private var discoveredSet: Set<String> {
        model.activeProfile.discoveredVesselIds
    }

    private var filteredVessels: [VesselSpec] {
        guard let rarity = filterRarity else { return VesselCatalog.all }
        return VesselCatalog.specs(matching: rarity)
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    // Collection Progress Strip
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Your Maritime Collection")
                                .font(.headline)
                            Spacer()
                            Text("\(discoveredSet.count) / \(VesselCatalog.all.count)")
                                .font(.headline.monospacedDigit())
                                .foregroundStyle(PelorusTheme.signalBrass)
                        }

                        HStack(spacing: 8) {
                            RarityCountBadge(
                                title: "All",
                                countText: "\(discoveredSet.count)/\(VesselCatalog.all.count)",
                                isSelected: filterRarity == nil,
                                accent: .white
                            ) {
                                filterRarity = nil
                            }
                            ForEach(VesselRarity.allCases, id: \.self) { rarity in
                                let specs = VesselCatalog.specs(matching: rarity)
                                let owned = specs.filter { discoveredSet.contains($0.id) }.count
                                RarityCountBadge(
                                    title: rarity.rawValue,
                                    countText: "\(owned)/\(specs.count)",
                                    isSelected: filterRarity == rarity,
                                    accent: PelorusTheme.color(for: rarity)
                                ) {
                                    filterRarity = rarity
                                }
                            }
                        }
                    }
                    .padding(14)
                    .background(PelorusTheme.panelGlass, in: RoundedRectangle(cornerRadius: 16))

                    // Interactive 3D Rotatable Ship Turntable Stage
                    VStack(alignment: .leading, spacing: 12) {
                        ZStack(alignment: .topTrailing) {
                            ShipTurntable3DView(spec: selectedSpec)
                                .frame(height: 230)
                                .clipShape(RoundedRectangle(cornerRadius: 16))

                            Button {
                                MaritimeSoundEngine.shared.play(.shipHorn(fundamentalHz: selectedSpec.hornFundamentalHz))
                            } label: {
                                Label("Horn", systemImage: "speaker.wave.3.fill")
                                    .font(.caption.weight(.bold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(.ultraThinMaterial, in: Capsule())
                            }
                            .padding(10)
                        }

                        HStack {
                            Text(selectedSpec.name)
                                .font(.title3.weight(.bold))
                            Spacer()
                            Text(selectedSpec.rarity.rawValue.uppercased())
                                .font(.caption2.weight(.heavy))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(PelorusTheme.color(for: selectedSpec.rarity).opacity(0.22), in: Capsule())
                                .foregroundStyle(PelorusTheme.color(for: selectedSpec.rarity))
                        }

                        HStack(spacing: 16) {
                            Label("\(Int(selectedSpec.lengthMeters))m long", systemImage: "ruler")
                            Label("\(String(format: "%.1f", selectedSpec.maxSpeedKnots)) kt", systemImage: "speedometer")
                            Label("MID \(selectedSpec.sampleMidPrefix)", systemImage: "antenna.radiowaves.left.and.right")
                        }
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(PelorusTheme.mutedMist)

                        Text(selectedSpec.kidSummary)
                            .font(.subheadline)
                            .foregroundStyle(PelorusTheme.warmSand)

                        if !model.activeProfile.kidsIconOnlyMode {
                            Divider()
                            Text("Maritime & AIS Engineering")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(PelorusTheme.signalBrass)
                            Text(selectedSpec.engineeringNotes)
                                .font(.caption)
                                .foregroundStyle(PelorusTheme.mutedMist)
                        }
                    }
                    .padding(16)
                    .background(PelorusTheme.panelGlass, in: RoundedRectangle(cornerRadius: 18))

                    // Grid of All 30 Vessels
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 10)], spacing: 10) {
                        ForEach(filteredVessels) { spec in
                            let unlocked = discoveredSet.contains(spec.id)
                            Button {
                                selectedSpec = spec
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: spec.sfSymbol)
                                        .font(.title3)
                                        .foregroundStyle(unlocked ? PelorusTheme.color(for: spec.rarity) : .gray)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(unlocked ? spec.name : "Undiscovered (\(spec.name.components(separatedBy: " ").last ?? "Ship"))")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(unlocked ? PelorusTheme.warmSand : .gray)
                                            .lineLimit(1)
                                        Text(spec.rarity.rawValue)
                                            .font(.caption2)
                                            .foregroundStyle(PelorusTheme.mutedMist)
                                    }
                                    Spacer()
                                }
                                .padding(10)
                                .background(
                                    selectedSpec.id == spec.id
                                        ? Color.white.opacity(0.16)
                                        : PelorusTheme.panelGlass,
                                    in: RoundedRectangle(cornerRadius: 12)
                                )
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(PelorusTheme.abyssInk.ignoresSafeArea())
            .navigationTitle("Maritime Encyclopedia")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

private struct RarityCountBadge: View {
    let title: String
    let countText: String
    let isSelected: Bool
    let accent: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Text(title)
                    .font(.caption2.weight(.semibold))
                Text(countText)
                    .font(.caption2.monospacedDigit())
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(isSelected ? accent.opacity(0.24) : Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
            .foregroundStyle(isSelected ? accent : PelorusTheme.mutedMist)
        }
    }
}

private struct ShipTurntable3DView: UIViewRepresentable {
    let spec: VesselSpec

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        let scene = SCNScene()
        scene.background.contents = UIColor(red: 0.05, green: 0.12, blue: 0.20, alpha: 1.0)
        view.scene = scene
        view.allowsCameraControl = true
        view.antialiasingMode = .multisampling4X

        let lightNode = SCNNode()
        let light = SCNLight()
        light.type = .directional
        light.intensity = 1200
        lightNode.light = light
        lightNode.eulerAngles = SCNVector3(-0.7, 0.6, 0)
        scene.rootNode.addChildNode(lightNode)

        let ambNode = SCNNode()
        let amb = SCNLight()
        amb.type = .ambient
        amb.intensity = 550
        ambNode.light = amb
        scene.rootNode.addChildNode(ambNode)

        let camNode = SCNNode()
        camNode.camera = SCNCamera()
        camNode.position = SCNVector3(16, 11, 20)
        camNode.look(at: SCNVector3(0, 1.5, 0))
        scene.rootNode.addChildNode(camNode)
        view.pointOfView = camNode

        return view
    }

    func updateUIView(_ view: SCNView, context: Context) {
        guard let scene = view.scene else { return }
        scene.rootNode.childNodes
            .filter { $0.name == "turntable_ship" }
            .forEach { $0.removeFromParentNode() }

        let holder = SCNNode()
        holder.name = "turntable_ship"
        let modelNode = ProceduralShipMeshes.makeVesselNode(for: spec, scale: 0.85)
        holder.addChildNode(modelNode)

        let spin = SCNAction.repeatForever(SCNAction.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 14.0))
        holder.runAction(spin)
        scene.rootNode.addChildNode(holder)
    }
}
