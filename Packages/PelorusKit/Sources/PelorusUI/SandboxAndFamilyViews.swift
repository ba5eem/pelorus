import SwiftUI
import PelorusCore

/// Unified Custom Ocean Builder, Family Profiles, Accessibility Comfort Controls,
/// and Cyclebyte's Free · Ad-Free · Zero-Tracking · MIT Open-Source Charter.
public struct SandboxBuilderView: View {
    @ObservedObject var model: PelorusAppModel
    let onLaunch: () -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var draft = SandboxConfiguration(
        title: "Golden Hour Lagoon",
        harborId: "cebu",
        mode: .harborMaster,
        vesselCount: 6,
        weather: .clear,
        timeOfDay: .sunset,
        includeMarineWildlife: true,
        randomEmergencies: false,
        ghostRadarContacts: false,
        seed: UInt64.random(in: 1000...999_999)
    )
    @State private var newMemberName: String = ""
    @State private var newMemberKidsMode: Bool = false

    public init(model: PelorusAppModel, onLaunch: @escaping () -> Void) {
        self.model = model
        self.onLaunch = onLaunch
    }

    public var body: some View {
        NavigationStack {
            Form {
                // 1. Offline Family Profiles & Kids Icon-Only Comfort
                Section("Family Profiles (100% Local on Device)") {
                    ForEach(model.appState.profiles) { prof in
                        Button {
                            model.switchProfile(to: prof.id)
                        } label: {
                            HStack {
                                Image(systemName: prof.avatarSymbol)
                                    .foregroundStyle(PelorusTheme.signalBrass)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(prof.name)
                                        .font(.headline)
                                        .foregroundStyle(PelorusTheme.warmSand)
                                    Text("\(prof.totalMarinerStars) ★ · \(prof.discoveredVesselIds.count)/30 Ships\(prof.kidsIconOnlyMode ? " · Young Explorer" : "")")
                                        .font(.caption)
                                        .foregroundStyle(PelorusTheme.mutedMist)
                                }
                                Spacer()
                                if prof.id == model.activeProfile.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(PelorusTheme.signalSeafoam)
                                }
                            }
                        }
                    }

                    Toggle(
                        "Young Explorer Mode (Icon-Only + Peaceful Tide)",
                        isOn: Binding(
                            get: { model.activeProfile.kidsIconOnlyMode },
                            set: { _ in model.toggleKidsIconMode() }
                        )
                    )

                    HStack {
                        TextField("Add Family Member", text: $newMemberName)
                        Toggle("Ages 5–8", isOn: $newMemberKidsMode)
                            .labelsHidden()
                        Button("Add") {
                            model.addFamilyProfile(
                                name: newMemberName,
                                avatarSymbol: newMemberKidsMode ? "tortoise.fill" : "sailboat.fill",
                                kidsMode: newMemberKidsMode
                            )
                            newMemberName = ""
                        }
                        .disabled(newMemberName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }

                // 2. Accessibility & Tactile Comfort
                Section("Accessibility & Tactile Comfort") {
                    Toggle(
                        "Calm Tide Tempo (0.65× Unhurried Speed)",
                        isOn: Binding(
                            get: { model.appState.calmTidePreferred },
                            set: { _ in model.toggleCalmTide() }
                        )
                    )
                    Toggle(
                        "Harbor Soundscape & Ship Horns",
                        isOn: Binding(
                            get: { model.appState.soundEnabled },
                            set: { _ in model.toggleSound() }
                        )
                    )
                    Toggle(
                        "Core Haptics (Brass Pelorus & Mooring Ticks)",
                        isOn: Binding(
                            get: { model.appState.hapticsEnabled },
                            set: { _ in model.toggleHaptics() }
                        )
                    )
                }

                // 3. Custom Ocean Sandbox (Capped at <=8 Active Ships per Cognitive iMOT Research!)
                Section("Custom Ocean Diorama") {
                    TextField("Harbor Scenario Name", text: $draft.title)

                    Picker("Harbor", selection: $draft.harborId) {
                        ForEach(HarborWorldCatalog.all) { env in
                            Text(env.name).tag(env.id)
                        }
                    }

                    Stepper("Simultaneous Ships: \(draft.vesselCount)", value: $draft.vesselCount, in: 2...8)

                    Picker("Weather", selection: $draft.weather) {
                        ForEach(WeatherCondition.allCases) { w in
                            Text(w.rawValue).tag(w)
                        }
                    }
                    .pickerStyle(.segmented)

                    Picker("Lighting", selection: $draft.timeOfDay) {
                        ForEach(TimeOfDay.allCases) { t in
                            Text(t.rawValue).tag(t)
                        }
                    }
                    .pickerStyle(.segmented)

                    Toggle("Marine Wildlife (Whales, Dolphins, Turtles)", isOn: $draft.includeMarineWildlife)
                    Toggle("Storm Drift Tugboat Rescues", isOn: $draft.randomEmergencies)
                    Toggle("Sea Fog Multipath Ghosts (Brass Pelorus)", isOn: $draft.ghostRadarContacts)

                    Button {
                        model.startSandbox(draft)
                        onLaunch()
                    } label: {
                        Label("Sail This Custom Ocean", systemImage: "sailboat.fill")
                            .font(.headline)
                            .foregroundStyle(PelorusTheme.signalBrass)
                    }
                }

                // 4. Cyclebyte Open-Source & Zero-Tracking Charter
                Section("Pelorus by Cyclebyte") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Free. No ads. No tracking. Open Source.")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(PelorusTheme.signalSeafoam)
                        Text("Pelorus runs 100% offline on your iPhone and iPad with zero accounts, zero subscriptions, zero analytics SDKs, and genuine ITU-R M.1371 !AIVDM maritime physics under the MIT License.")
                            .font(.caption)
                            .foregroundStyle(PelorusTheme.mutedMist)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("World & Family")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.bold)
                }
            }
        }
    }
}
