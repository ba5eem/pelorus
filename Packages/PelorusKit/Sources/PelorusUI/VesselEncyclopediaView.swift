import SwiftUI
import SceneKit
import PelorusCore

/// Salt-worn canvas & parchment Illustrated Harbor Logbook (`#F7F2E7` / `#122334` AAA contrast).
/// Features rotatable 3D miniature models, authentic brass horn pull-cords, marine wildlife sketches,
/// and 1-tap 100% offline Read-Aloud (`AVSpeechSynthesizer`) for pre-literate children!
public struct VesselEncyclopediaView: View {
    @ObservedObject var model: PelorusAppModel
    @Environment(\.dismiss) private var dismiss

    private enum LogbookSection: String, CaseIterable, Identifiable {
        case vessels = "Ships (30)"
        case wildlife = "Sea Life (6)"
        var id: String { rawValue }
    }

    @State private var section: LogbookSection = .vessels
    @State private var selectedSpec: VesselSpec = VesselCatalog.all[0]
    @State private var selectedSpecies: WildlifeSpecies = .humpbackMother
    @State private var filterRarity: VesselRarity?

    public init(model: PelorusAppModel) {
        self.model = model
    }

    private var discoveredVessels: Set<String> {
        model.activeProfile.discoveredVesselIds
    }

    private var discoveredAnimals: Set<WildlifeSpecies> {
        model.activeProfile.discoveredWildlife
    }

    private var filteredVessels: [VesselSpec] {
        guard let rarity = filterRarity else { return VesselCatalog.all }
        return VesselCatalog.specs(matching: rarity)
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    // Section Switcher (Ships vs. Marine Wildlife)
                    Picker("Logbook Section", selection: $section) {
                        ForEach(LogbookSection.allCases) { s in
                            Text(s.rawValue).tag(s)
                        }
                    }
                    .pickerStyle(.segmented)

                    if section == .vessels {
                        vesselsSection
                    } else {
                        wildlifeSection
                    }
                }
                .padding(16)
            }
            .background(PelorusTheme.logbookParchment.ignoresSafeArea())
            .navigationTitle("Harbor Logbook")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        OfflineReadAloudNarrator.shared.stop()
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
        }
        .environment(\.colorScheme, .light)
    }

    private var vesselsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Interactive 3D Miniature Turntable + Brass Horn Pull-Cord + Offline Read-Aloud
            VStack(alignment: .leading, spacing: 12) {
                ZStack(alignment: .topTrailing) {
                    ShipTurntable3DView(spec: selectedSpec)
                        .frame(height: 225)
                        .clipShape(RoundedRectangle(cornerRadius: 18))

                    HStack(spacing: 8) {
                        Button {
                            OfflineReadAloudNarrator.shared.speak("\(selectedSpec.name). \(selectedSpec.kidSummary)")
                        } label: {
                            Label("Read Aloud", systemImage: "mouth.fill")
                                .font(.system(.caption, design: .rounded).weight(.bold))
                                .foregroundStyle(PelorusTheme.warmSand)
                                .padding(.horizontal, 12)
                                .frame(minHeight: 38)
                                .background(PelorusTheme.abyssInk.opacity(0.84), in: Capsule())
                        }
                        .accessibilityLabel("Read Aloud \(selectedSpec.name)")

                        Button {
                            MaritimeSoundEngine.shared.play(.shipHorn(fundamentalHz: selectedSpec.hornFundamentalHz))
                        } label: {
                            Label("Horn", systemImage: "speaker.wave.3.fill")
                                .font(.system(.caption, design: .rounded).weight(.bold))
                                .foregroundStyle(PelorusTheme.abyssInk)
                                .padding(.horizontal, 12)
                                .frame(minHeight: 38)
                                .background(PelorusTheme.signalBrass, in: Capsule())
                        }
                        .accessibilityLabel("Sound \(selectedSpec.name) Horn")
                    }
                    .padding(10)
                }

                HStack(alignment: .firstTextBaseline) {
                    Text("\(selectedSpec.preferredDock.emblemGlyph) \(selectedSpec.name)")
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .foregroundStyle(PelorusTheme.logbookNavyInk)
                    Spacer()
                    Text(selectedSpec.rarity.rawValue.uppercased())
                        .font(.system(.caption2, design: .rounded).weight(.heavy))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(PelorusTheme.color(for: selectedSpec.rarity).opacity(0.16), in: Capsule())
                        .foregroundStyle(PelorusTheme.color(for: selectedSpec.rarity))
                }

                HStack(spacing: 16) {
                    Label("\(Int(selectedSpec.lengthMeters))m", systemImage: "ruler")
                    Label("\(String(format: "%.1f", selectedSpec.maxSpeedKnots)) kt", systemImage: "speedometer")
                    Label("\(selectedSpec.preferredDock.shapeSpokenName) Pier", systemImage: selectedSpec.preferredDock.sfSymbol)
                }
                .font(.system(.caption, design: .monospaced).weight(.semibold))
                .foregroundStyle(PelorusTheme.logbookMutedSlate)

                // Optical New York Serif Field Story
                Text(selectedSpec.kidSummary)
                    .font(.system(.body, design: .serif))
                    .foregroundStyle(PelorusTheme.logbookNavyInk)
                    .fixedSize(horizontal: false, vertical: true)

                if !model.activeProfile.kidsIconOnlyMode {
                    Divider()
                    Text("MARITIME & AIS ENGINEERING")
                        .font(.system(.caption2, design: .rounded).weight(.heavy))
                        .tracking(0.8)
                        .foregroundStyle(PelorusTheme.logbookMutedSlate)
                    Text(selectedSpec.engineeringNotes)
                        .font(.system(.footnote, design: .serif))
                        .foregroundStyle(PelorusTheme.logbookMutedSlate)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(16)
            .background(PelorusTheme.logbookCardCream, in: RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(PelorusTheme.logbookNavyInk.opacity(0.10), lineWidth: 1)
            )

            // Rarity Filter Strip
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    RarityFilterPill(
                        title: "All \(discoveredVessels.count)/\(VesselCatalog.all.count)",
                        isSelected: filterRarity == nil
                    ) {
                        filterRarity = nil
                    }
                    ForEach(VesselRarity.allCases, id: \.self) { rarity in
                        let specs = VesselCatalog.specs(matching: rarity)
                        let owned = specs.filter { discoveredVessels.contains($0.id) }.count
                        RarityFilterPill(
                            title: "\(rarity.rawValue) \(owned)/\(specs.count)",
                            isSelected: filterRarity == rarity
                        ) {
                            filterRarity = rarity
                        }
                    }
                }
            }

            // 30-Vessel Stamp Grid
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 148), spacing: 12)], spacing: 12) {
                ForEach(filteredVessels) { spec in
                    let isUnlocked = discoveredVessels.contains(spec.id)
                    let isCurrent = (selectedSpec.id == spec.id)
                    Button {
                        selectedSpec = spec
                        MaritimeSoundEngine.shared.play(.shipHorn(fundamentalHz: spec.hornFundamentalHz))
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(spec.preferredDock.emblemGlyph)
                                    .font(.headline)
                                    .foregroundStyle(PelorusTheme.color(for: spec.preferredDock))
                                Image(systemName: spec.sfSymbol)
                                    .foregroundStyle(isUnlocked ? PelorusTheme.logbookNavyInk : PelorusTheme.logbookMutedSlate.opacity(0.45))
                                Spacer()
                                if isUnlocked {
                                    Image(systemName: "seal.fill")
                                        .font(.caption)
                                        .foregroundStyle(PelorusTheme.signalBrass)
                                }
                            }
                            Text(spec.name)
                                .font(.system(.subheadline, design: .rounded).weight(.bold))
                                .foregroundStyle(PelorusTheme.logbookNavyInk)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                            Text(isUnlocked ? "Stamped in Harbor" : "Sail to Spot")
                                .font(.system(.caption2, design: .rounded))
                                .foregroundStyle(PelorusTheme.logbookMutedSlate)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(PelorusTheme.logbookCardCream, in: RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(
                                    isCurrent ? PelorusTheme.logbookNavyInk : PelorusTheme.logbookNavyInk.opacity(0.10),
                                    lineWidth: isCurrent ? 2.0 : 1.0
                                )
                        )
                    }
                }
            }
        }
    }

    private var wildlifeSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 12) {
                ZStack(alignment: .topTrailing) {
                    WildlifeTurntable3DView(species: selectedSpecies)
                        .frame(height: 205)
                        .clipShape(RoundedRectangle(cornerRadius: 18))

                    HStack(spacing: 8) {
                        Button {
                            OfflineReadAloudNarrator.shared.speak("\(selectedSpecies.rawValue). \(selectedSpecies.funFact)")
                        } label: {
                            Label("Read Aloud", systemImage: "mouth.fill")
                                .font(.system(.caption, design: .rounded).weight(.bold))
                                .foregroundStyle(PelorusTheme.warmSand)
                                .padding(.horizontal, 12)
                                .frame(minHeight: 38)
                                .background(PelorusTheme.abyssInk.opacity(0.84), in: Capsule())
                        }

                        Button {
                            MaritimeSoundEngine.shared.play(.whaleSong)
                        } label: {
                            Label("Call", systemImage: "waveform")
                                .font(.system(.caption, design: .rounded).weight(.bold))
                                .foregroundStyle(PelorusTheme.abyssInk)
                                .padding(.horizontal, 12)
                                .frame(minHeight: 38)
                                .background(PelorusTheme.signalSeafoam, in: Capsule())
                        }
                    }
                    .padding(10)
                }

                Text(selectedSpecies.rawValue)
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(PelorusTheme.logbookNavyInk)

                Text(selectedSpecies.funFact)
                    .font(.system(.body, design: .serif))
                    .foregroundStyle(PelorusTheme.logbookNavyInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .background(PelorusTheme.logbookCardCream, in: RoundedRectangle(cornerRadius: 20))

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 148), spacing: 12)], spacing: 12) {
                ForEach(WildlifeSpecies.allCases, id: \.self) { sp in
                    let spotted = discoveredAnimals.contains(sp)
                    let isSel = (selectedSpecies == sp)
                    Button {
                        selectedSpecies = sp
                        MaritimeSoundEngine.shared.play(.whaleSong)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Image(systemName: sp.sfSymbol)
                                    .font(.title3)
                                    .foregroundStyle(PelorusTheme.signalSeafoam)
                                Spacer()
                                if spotted {
                                    Image(systemName: "checkmark.seal.fill")
                                        .foregroundStyle(PelorusTheme.signalBrass)
                                }
                            }
                            Text(sp.rawValue)
                                .font(.system(.subheadline, design: .rounded).weight(.bold))
                                .foregroundStyle(PelorusTheme.logbookNavyInk)
                                .multilineTextAlignment(.leading)
                            Text(spotted ? "Spotted at Sea!" : "Tap Ripples at Sea")
                                .font(.system(.caption2, design: .rounded))
                                .foregroundStyle(PelorusTheme.logbookMutedSlate)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(PelorusTheme.logbookCardCream, in: RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(isSel ? PelorusTheme.logbookNavyInk : PelorusTheme.logbookNavyInk.opacity(0.10), lineWidth: isSel ? 2 : 1)
                        )
                    }
                }
            }
        }
    }
}

private struct RarityFilterPill: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(.caption, design: .rounded).weight(.bold))
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(
                    isSelected ? PelorusTheme.logbookNavyInk : PelorusTheme.logbookCardCream,
                    in: Capsule()
                )
                .foregroundStyle(isSelected ? PelorusTheme.logbookParchment : PelorusTheme.logbookNavyInk)
        }
    }
}

private struct ShipTurntable3DView: UIViewRepresentable {
    let spec: VesselSpec

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        let scene = SCNScene()
        scene.background.contents = UIColor(red: 0.08, green: 0.25, blue: 0.38, alpha: 1.0)
        view.scene = scene
        view.allowsCameraControl = true
        view.antialiasingMode = .multisampling4X

        let lightNode = SCNNode()
        let light = SCNLight()
        light.type = .directional
        light.intensity = 1220
        lightNode.light = light
        lightNode.eulerAngles = SCNVector3(-0.7, 0.6, 0)
        scene.rootNode.addChildNode(lightNode)

        let ambNode = SCNNode()
        let amb = SCNLight()
        amb.type = .ambient
        amb.intensity = 580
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

private struct WildlifeTurntable3DView: UIViewRepresentable {
    let species: WildlifeSpecies

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        let scene = SCNScene()
        scene.background.contents = UIColor(red: 0.08, green: 0.36, blue: 0.48, alpha: 1.0)
        view.scene = scene
        view.allowsCameraControl = true
        view.antialiasingMode = .multisampling4X

        let lightNode = SCNNode()
        let light = SCNLight()
        light.type = .directional
        light.intensity = 1200
        lightNode.light = light
        lightNode.eulerAngles = SCNVector3(-0.7, 0.5, 0)
        scene.rootNode.addChildNode(lightNode)

        let ambNode = SCNNode()
        let amb = SCNLight()
        amb.type = .ambient
        amb.intensity = 620
        ambNode.light = amb
        scene.rootNode.addChildNode(ambNode)

        let camNode = SCNNode()
        camNode.camera = SCNCamera()
        camNode.position = SCNVector3(11, 7, 14)
        camNode.look(at: SCNVector3(0, 0.5, 0))
        scene.rootNode.addChildNode(camNode)
        view.pointOfView = camNode
        return view
    }

    func updateUIView(_ view: SCNView, context: Context) {
        guard let scene = view.scene else { return }
        scene.rootNode.childNodes
            .filter { $0.name == "turntable_wildlife" }
            .forEach { $0.removeFromParentNode() }

        let holder = SCNNode()
        holder.name = "turntable_wildlife"
        holder.addChildNode(ProceduralShipMeshes.makeWildlifeNode(for: species))
        holder.runAction(SCNAction.repeatForever(SCNAction.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 12.0)))
        scene.rootNode.addChildNode(holder)
    }
}
