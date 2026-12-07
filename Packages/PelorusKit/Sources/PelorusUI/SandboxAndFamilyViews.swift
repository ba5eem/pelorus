import SwiftUI
import PelorusCore

// MARK: - Endless Sandbox Scenario Creator

public struct SandboxBuilderView: View {
    @ObservedObject var model: PelorusAppModel
    let onLaunch: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var draft = SandboxConfiguration(
        title: "Custom Cebu Sunset",
        harborId: "cebu",
        mode: .explorer,
        vesselCount: 12,
        weather: .clear,
        timeOfDay: .sunset,
        includeMarineWildlife: true,
        randomEmergencies: false,
        ghostRadarContacts: false,
        seed: UInt64.random(in: 1000...999_999)
    )

    public init(model: PelorusAppModel, onLaunch: @escaping () -> Void) {
        self.model = model
        self.onLaunch = onLaunch
    }

    public var body: some View {
        NavigationStack {
            Form {
                Section("Create Your Ocean World") {
                    TextField("Scenario Name", text: $draft.title)

                    Picker("Location", selection: $draft.harborId) {
                        ForEach(HarborWorldCatalog.all) { env in
                            Text(env.name).tag(env.id)
                        }
                    }

                    Picker("Play Style", selection: $draft.mode) {
                        ForEach(GameMode.allCases) { m in
                            Text(m.rawValue).tag(m)
                        }
                    }

                    Stepper("Vessels: \(draft.vesselCount)", value: $draft.vesselCount, in: 3...24)
                }

                Section("Atmosphere & Sea Life") {
                    Picker("Weather", selection: $draft.weather) {
                        ForEach(WeatherCondition.allCases) { w in
                            Text(w.rawValue).tag(w)
                        }
                    }
                    .pickerStyle(.segmented)

                    Picker("Time of Day", selection: $draft.timeOfDay) {
                        ForEach(TimeOfDay.allCases) { t in
                            Text(t.rawValue).tag(t)
                        }
                    }
                    .pickerStyle(.segmented)

                    Toggle("Marine Wildlife (Whales, Dolphins, Turtles)", isOn: $draft.includeMarineWildlife)
                    Toggle("Random Mechanical Emergencies", isOn: $draft.randomEmergencies)
                    Toggle("Ghost Radar Contacts (*FF Checksums)", isOn: $draft.ghostRadarContacts)
                }

                Section {
                    Button {
                        var fresh = draft
                        fresh.id = UUID()
                        model.saveSandboxScenario(fresh)
                    } label: {
                        Label("Save Scenario Locally", systemImage: "tray.and.arrow.down.fill")
                    }

                    Button {
                        model.startSandbox(draft)
                        onLaunch()
                    } label: {
                        Label("Set Sail Now", systemImage: "play.fill")
                            .font(.headline)
                            .foregroundStyle(PelorusTheme.signalVermilion)
                    }
                }

                if !model.appState.savedSandboxes.isEmpty {
                    Section("Saved Local Scenarios") {
                        ForEach(model.appState.savedSandboxes) { saved in
                            Button {
                                model.startSandbox(saved)
                                onLaunch()
                            } label: {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(saved.title)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(PelorusTheme.warmSand)
                                    Text("\(HarborWorldCatalog.harbor(forId: saved.harborId).name) · \(saved.vesselCount) ships · \(saved.weather.rawValue) · \(saved.timeOfDay.rawValue)")
                                        .font(.caption)
                                        .foregroundStyle(PelorusTheme.mutedMist)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Endless Sandbox")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Family Mode, Local Profiles & Cyclebyte Open-Source Manifesto

public struct FamilyAndAboutView: View {
    @ObservedObject var model: PelorusAppModel
    @Environment(\.dismiss) private var dismiss

    @State private var newProfileName: String = ""
    @State private var newAvatar: String = "sailboat.fill"
    @State private var newProfileKidsMode: Bool = false

    private let avatarChoices = [
        "sailboat.fill", "ferry.fill", "tortoise.fill", "fish.fill", "safari.fill", "crown.fill"
    ]

    public init(model: PelorusAppModel) {
        self.model = model
    }

    public var body: some View {
        NavigationStack {
            List {
                Section("Family Profiles (100% On-Device)") {
                    ForEach(model.appState.profiles) { prof in
                        Button {
                            model.switchProfile(to: prof.id)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: prof.avatarSymbol)
                                    .font(.title3)
                                    .foregroundStyle(PelorusTheme.signalBrass)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(prof.name)
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(PelorusTheme.warmSand)
                                    Text("\(prof.rank.title) · \(prof.discoveredVesselIds.count)/\(VesselCatalog.all.count) Ships\(prof.kidsIconOnlyMode ? " · Kids Icon Mode" : "")")
                                        .font(.caption)
                                        .foregroundStyle(PelorusTheme.mutedMist)
                                }
                                Spacer()
                                if prof.id == model.appState.activeProfileId {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(PelorusTheme.signalSeafoam)
                                }
                            }
                        }
                    }
                }

                Section("Add Family Member") {
                    TextField("Name (e.g. Elisha)", text: $newProfileName)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(avatarChoices, id: \.self) { sym in
                                Button {
                                    newAvatar = sym
                                } label: {
                                    Image(systemName: sym)
                                        .font(.title3)
                                        .padding(10)
                                        .background(
                                            newAvatar == sym ? PelorusTheme.signalVermilion : Color.white.opacity(0.08),
                                            in: Circle()
                                        )
                                        .foregroundStyle(.white)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    Toggle("Kids Icon-Only Interface (No Reading Needed)", isOn: $newProfileKidsMode)

                    Button {
                        model.addFamilyProfile(name: newProfileName, avatarSymbol: newAvatar, kidsMode: newProfileKidsMode)
                        newProfileName = ""
                    } label: {
                        Label("Create Local Profile", systemImage: "person.badge.plus")
                    }
                    .disabled(newProfileName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }

                Section("Co-Op Living Room Ideas") {
                    Label("AR Lookout Co-Op: Place the harbor on your floor in Tabletop AR—one player walks around spotting hulls while the other routes docks!", systemImage: "arkit")
                        .font(.caption)
                    Label("Daily Pass & Play: Take turns on the Offline Daily Challenge—every device gets the exact same harbor seed from today's date.", systemImage: "arrow.triangle.2.circlepath")
                        .font(.caption)
                }

                Section("Cyclebyte Philosophy") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Pelorus by Cyclebyte")
                            .font(.headline)
                        Text("Free. No ads. No tracking. Open Source.")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(PelorusTheme.signalSeafoam)
                        Text("Pelorus runs 100% offline on your iPhone or iPad. There are no accounts, no analytics SDKs, no subscriptions, no dark patterns, and zero network telemetry—born from Baseem Missaghi's original 2018 AIS-to-AR maritime project in Honolulu.")
                            .font(.caption)
                            .foregroundStyle(PelorusTheme.mutedMist)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Family & Cyclebyte")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
