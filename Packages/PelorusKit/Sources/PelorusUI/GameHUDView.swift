import SwiftUI
import PelorusCore

/// Diegetic perimeter instrument layer leaving 92%+ of the screen completely open to living water.
/// Zero bottom dock-picker button drawers, zero dashboard cards, and full VoiceOver Spatial Harbor Rotor actions.
public struct GameHUDView: View {
    @ObservedObject var model: PelorusAppModel
    let onOpenArchipelago: () -> Void
    let onOpenLogbook: () -> Void
    let onOpenSandboxAndFamily: () -> Void

    private var kidsMode: Bool {
        model.activeProfile.kidsIconOnlyMode
    }

    public init(
        model: PelorusAppModel,
        onOpenArchipelago: @escaping () -> Void,
        onOpenLogbook: @escaping () -> Void,
        onOpenSandboxAndFamily: @escaping () -> Void
    ) {
        self.model = model
        self.onOpenArchipelago = onOpenArchipelago
        self.onOpenLogbook = onOpenLogbook
        self.onOpenSandboxAndFamily = onOpenSandboxAndFamily
    }

    public var body: some View {
        GeometryReader { geo in
            ZStack {
                // Invisible VoiceOver Spatial Harbor Accessibility Nodes for Blind/Low-Vision & Switch Control!
                VoiceOverSpatialHarborLayer(model: model)

                // Whisper-Light Floating Sky Wordmark on First Cold Launch (Dissolves Forever on First Touch!)
                if !model.hasTouchedOceanOnce && !model.isInterruptedResumeCushion {
                    VStack(spacing: 4) {
                        Text("P E L O R U S")
                            .font(.system(size: 26, weight: .heavy, design: .rounded))
                            .tracking(4)
                            .foregroundStyle(PelorusTheme.warmSand)
                            .shadow(color: .black.opacity(0.32), radius: 8, y: 3)
                        if !kidsMode {
                            Text("by Cyclebyte")
                                .font(.system(.caption, design: .rounded).weight(.semibold))
                                .foregroundStyle(PelorusTheme.warmSand.opacity(0.85))
                                .shadow(color: .black.opacity(0.3), radius: 4, y: 2)
                        }
                    }
                    .padding(.top, 74)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .allowsHitTesting(false)
                    .transition(.opacity)
                }

                // 8-Second Horizon Arrival Forecast Pip (Inspired by Threes! Next-Tile Strategic Foresight)
                if let forecast = model.upcomingForecast, forecast.secondsUntilArrival <= 8.0 {
                    let normX = max(-0.38, min(0.38, forecast.entryPoint.x / 520.0))
                    HorizonArrivalPipView(forecast: forecast)
                        .position(
                            x: geo.size.width * (0.5 + CGFloat(normX)),
                            y: 66
                        )
                        .allowsHitTesting(false)
                }

                // Main Perimeter Frame (Top Corner Pins + Bottom Thumb-Arc Instruments)
                VStack {
                    // TOP PERIMETER: Archipelago Compass (Left) · Peaceful Bell & Optical Prism Menu (Right)
                    HStack(spacing: 10) {
                        Button(action: onOpenArchipelago) {
                            HStack(spacing: 7) {
                                Image(systemName: "map.fill")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(PelorusTheme.signalBrass)
                                if !model.isEndlessSandbox && !model.peacefulTideEnabled {
                                    Text("\(model.completedObjectives)/\(model.targetObjectives)")
                                        .font(.system(.footnote, design: .rounded).monospacedDigit().weight(.bold))
                                        .foregroundStyle(PelorusTheme.warmSand)
                                } else if !kidsMode {
                                    Text(model.harbor.name)
                                        .font(.system(.footnote, design: .rounded).weight(.bold))
                                        .foregroundStyle(PelorusTheme.warmSand)
                                }
                            }
                            .frame(minWidth: 48, minHeight: 48)
                            .padding(.horizontal, 12)
                            .background(PelorusTheme.panelGlass, in: Capsule())
                            .overlay(Capsule().strokeBorder(PelorusTheme.signalBrass.opacity(0.45), lineWidth: 1))
                        }
                        .accessibilityLabel("Archipelago Chart and Daily Tide. Progress \(model.completedObjectives) of \(model.targetObjectives)")

                        Spacer()

                        // Peaceful Tide Harbor Bell (Instant Cozy Zero-Fail Sanctuary Toggle Anytime!)
                        Button {
                            model.togglePeacefulTideBell()
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: model.peacefulTideEnabled ? "bell.and.waves.left.and.right.fill" : "bell.fill")
                                    .font(.system(size: 15, weight: .bold))
                                if model.peacefulTideEnabled && !kidsMode {
                                    Text("Peaceful")
                                        .font(.system(.caption, design: .rounded).weight(.bold))
                                }
                            }
                            .foregroundStyle(model.peacefulTideEnabled ? PelorusTheme.abyssInk : PelorusTheme.warmSand)
                            .frame(minWidth: 48, minHeight: 48)
                            .padding(.horizontal, model.peacefulTideEnabled && !kidsMode ? 12 : 0)
                            .background(
                                model.peacefulTideEnabled ? PelorusTheme.signalSeafoam : PelorusTheme.panelGlass,
                                in: Capsule()
                            )
                        }
                        .accessibilityLabel(model.peacefulTideEnabled ? "Peaceful Tide Active, Zero Collisions" : "Ring Peaceful Tide Bell")

                        // Optical Camera Prism & Quiet Settings Menu (48x48pt)
                        Menu {
                            Section("Camera & Seated AR") {
                                ForEach(ViewingPerspective.allCases) { p in
                                    Button {
                                        model.perspective = p
                                    } label: {
                                        Label(
                                            p == .classic ? "Harbor Diorama" : (p == .observationTower ? "Lighthouse Watch" : "Seated Tabletop AR"),
                                            systemImage: model.perspective == p ? "checkmark.circle.fill" : p.sfSymbol
                                        )
                                    }
                                }
                            }
                            Section("Tide & Comfort") {
                                Button {
                                    model.toggleCalmTide()
                                } label: {
                                    Label(
                                        model.calmTideEnabled ? "Calm Tide Tempo (0.65× On)" : "Calm Tide Tempo (0.65×)",
                                        systemImage: "tortoise.fill"
                                    )
                                }
                                Button {
                                    model.toggleSound()
                                } label: {
                                    Label(
                                        model.appState.soundEnabled ? "Mute Harbor Audio" : "Enable Harbor Audio",
                                        systemImage: model.appState.soundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill"
                                    )
                                }
                                Button {
                                    model.toggleHaptics()
                                } label: {
                                    Label(
                                        model.appState.hapticsEnabled ? "Disable Core Haptics" : "Enable Core Haptics",
                                        systemImage: "iphone.radiowaves.left.and.right"
                                    )
                                }
                            }
                            Section("World & Family") {
                                Button(action: onOpenSandboxAndFamily) {
                                    Label("Custom Ocean & Family Profiles", systemImage: "person.2.fill")
                                }
                                Button {
                                    model.replayCurrentVoyage()
                                } label: {
                                    Label("Restart Current Cove", systemImage: "arrow.counterclockwise")
                                }
                            }
                        } label: {
                            Image(systemName: model.perspective == .tabletopAR ? "arkit" : "cube.transparent.fill")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(PelorusTheme.warmSand)
                                .frame(width: 48, height: 48)
                                .background(PelorusTheme.panelGlass, in: Circle())
                                .overlay(Circle().strokeBorder(Color.white.opacity(0.16), lineWidth: 1))
                        }
                        .accessibilityLabel("Camera Perspective, Seated Tabletop AR, and Comfort Options")
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                    Spacer()

                    // BOTTOM ONE-HANDED THUMB COMFORT ARC
                    HStack(alignment: .bottom, spacing: 12) {
                        // Bottom-Left: Captain's Salt-Worn Canvas & Parchment Illustrated Logbook (48x48pt+)
                        Button(action: onOpenLogbook) {
                            HStack(spacing: 6) {
                                Image(systemName: "book.closed.fill")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundStyle(PelorusTheme.signalBrass)
                                if !kidsMode {
                                    let count = model.activeProfile.discoveredVesselIds.count + model.activeProfile.discoveredWildlife.count
                                    Text("\(count)")
                                        .font(.system(.footnote, design: .rounded).monospacedDigit().weight(.bold))
                                        .foregroundStyle(PelorusTheme.warmSand)
                                }
                            }
                            .frame(minWidth: 48, minHeight: 48)
                            .padding(.horizontal, kidsMode ? 0 : 12)
                            .background(PelorusTheme.panelGlass, in: Capsule())
                            .overlay(Capsule().strokeBorder(PelorusTheme.signalBrass.opacity(0.55), lineWidth: 1.2))
                        }
                        .accessibilityLabel("Illustrated Harbor Logbook")

                        Spacer()

                        // Bottom-Center: Machined Brass Pelorus Fog Sighting Ring
                        if model.shouldShowBrassPelorus {
                            BrassPelorusControl(model: model)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }

                        Spacer()

                        // Bottom-Right: 5-Second Brass Pocket-Watch Rewind & 2x Tide Flow
                        HStack(spacing: 8) {
                            if model.canRewind && !model.peacefulTideEnabled {
                                Button {
                                    model.triggerFiveSecondRewind()
                                } label: {
                                    Image(systemName: "gobackward.5")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(PelorusTheme.signalBrass)
                                        .frame(width: 48, height: 48)
                                        .background(PelorusTheme.panelGlass, in: Circle())
                                        .overlay(Circle().strokeBorder(PelorusTheme.signalBrass.opacity(0.55), lineWidth: 1.2))
                                }
                                .accessibilityLabel("Pocket Watch Rewind 5 Seconds")
                            }

                            Button {
                                model.toggleFastForward()
                            } label: {
                                Image(systemName: model.fastForwardEnabled ? "forward.fill" : "forward")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(model.fastForwardEnabled ? PelorusTheme.abyssInk : PelorusTheme.warmSand)
                                    .frame(width: 48, height: 48)
                                    .background(
                                        model.fastForwardEnabled ? PelorusTheme.signalBrass : PelorusTheme.panelGlass,
                                        in: Circle()
                                    )
                            }
                            .accessibilityLabel(model.fastForwardEnabled ? "Normal Tide Speed" : "Fast Forward Tide Speed")
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)
                }

                // Gentle Interruption Resume Cushion (When returning after an incoming call or lock screen)
                if model.isInterruptedResumeCushion {
                    Button {
                        model.resumeFromInterruptionCushion()
                    } label: {
                        VStack(spacing: 10) {
                            Image(systemName: "water.waves")
                                .font(.largeTitle)
                                .foregroundStyle(PelorusTheme.signalSeafoam)
                            Text("Harbor Safely Anchored")
                                .font(.system(.title3, design: .rounded).weight(.bold))
                                .foregroundStyle(PelorusTheme.warmSand)
                            if !kidsMode {
                                Text("Tap anywhere on the water to resume your watch")
                                    .font(.system(.subheadline, design: .rounded))
                                    .foregroundStyle(PelorusTheme.mutedMist)
                            }
                        }
                        .padding(24)
                        .background(PelorusTheme.abyssInk.opacity(0.88), in: RoundedRectangle(cornerRadius: 24))
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .strokeBorder(PelorusTheme.signalBrass.opacity(0.5), lineWidth: 1.5)
                        )
                    }
                }

                // Celebratory Mariner Star Ribbon Banner on Voyage Completion
                if case .victory(let stars, _) = model.outcome {
                    VoyageVictoryRibbonOverlay(
                        model: model,
                        stars: stars,
                        onNextCove: { model.startNextVoyageInArchipelago() },
                        onReplay: { model.replayCurrentVoyage() },
                        onOpenChart: onOpenArchipelago
                    )
                    .transition(.scale(scale: 0.94).combined(with: .opacity))
                }
            }
        }
        .animation(.spring(response: 0.34, dampingFraction: 0.82), value: model.shouldShowBrassPelorus)
        .animation(.easeOut(duration: 0.35), value: model.hasTouchedOceanOnce)
    }
}

// MARK: - 8-Second Horizon Next-Ship Bearing Pip

private struct HorizonArrivalPipView: View {
    let forecast: HorizonForecastPip

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "arrowtriangle.down.fill")
                .font(.system(size: 9, weight: .heavy))
            Text(forecast.isFogMystery ? "?" : (forecast.willNeedRescue ? "✚" : forecast.dockCategory.emblemGlyph))
                .font(.system(size: 13, weight: .black, design: .rounded))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(
            (forecast.willNeedRescue ? PelorusTheme.rescueBlaze : PelorusTheme.color(for: forecast.dockCategory))
                .opacity(0.90),
            in: Capsule()
        )
        .shadow(color: .black.opacity(0.28), radius: 4, y: 2)
    }
}

// MARK: - Celebratory 3-Star Mariner Ribbon Card

private struct VoyageVictoryRibbonOverlay: View {
    @ObservedObject var model: PelorusAppModel
    let stars: Int
    let onNextCove: () -> Void
    let onReplay: () -> Void
    let onOpenChart: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 10) {
                ForEach(1...3, id: \.self) { idx in
                    Image(systemName: idx <= stars ? "star.fill" : "star")
                        .font(.system(size: idx == 2 ? 36 : 28, weight: .bold))
                        .foregroundStyle(idx <= stars ? PelorusTheme.signalBrass : PelorusTheme.mutedMist.opacity(0.35))
                }
            }

            if !model.activeProfile.kidsIconOnlyMode {
                Text(model.activeMissionTitle)
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(PelorusTheme.warmSand)

                Text(stars == 3 ? "Master Mariner · Zero Near-Misses" : (stars == 2 ? "Shipshape Seamanship" : "Safe Harbor"))
                    .font(.system(.footnote, design: .rounded).weight(.semibold))
                    .foregroundStyle(PelorusTheme.signalSeafoam)
            }

            HStack(spacing: 12) {
                Button(action: onReplay) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.headline)
                        .foregroundStyle(PelorusTheme.warmSand)
                        .frame(width: 48, height: 48)
                        .background(Color.white.opacity(0.12), in: Circle())
                }
                .accessibilityLabel("Replay Cove")

                Button(action: onOpenChart) {
                    Image(systemName: "map.fill")
                        .font(.headline)
                        .foregroundStyle(PelorusTheme.signalBrass)
                        .frame(width: 48, height: 48)
                        .background(Color.white.opacity(0.12), in: Circle())
                }
                .accessibilityLabel("Open Archipelago Chart")

                Button(action: onNextCove) {
                    HStack(spacing: 8) {
                        Text(model.activeProfile.kidsIconOnlyMode ? "→" : "Next Cove")
                            .font(.system(.headline, design: .rounded).weight(.bold))
                        Image(systemName: "sailboat.fill")
                    }
                    .foregroundStyle(PelorusTheme.abyssInk)
                    .padding(.horizontal, 22)
                    .frame(height: 48)
                    .background(PelorusTheme.signalBrass, in: Capsule())
                }
                .accessibilityLabel("Sail to Next Cove")
            }
        }
        .padding(24)
        .background(PelorusTheme.abyssInk.opacity(0.92), in: RoundedRectangle(cornerRadius: 26))
        .overlay(
            RoundedRectangle(cornerRadius: 26)
                .strokeBorder(PelorusTheme.signalBrass.opacity(0.65), lineWidth: 1.6)
        )
        .shadow(color: .black.opacity(0.45), radius: 22, y: 10)
        .padding(24)
    }
}

// MARK: - VoiceOver Spatial Harbor Accessibility Rotor & Custom Actions

private struct VoiceOverSpatialHarborLayer: View {
    @ObservedObject var model: PelorusAppModel

    var body: some View {
        VStack {
            ForEach(model.vessels) { vessel in
                let spec = VesselCatalog.spec(forId: vessel.specId)
                let sector = compassSectorName(for: vessel.position)
                let status = vessel.state == .disabledDrifting
                    ? "drifting in distress"
                    : (!vessel.isVisiblyRevealed ? "concealed in sea fog" : "underway")

                Color.clear
                    .frame(width: 1, height: 1)
                    .accessibilityElement()
                    .accessibilityLabel("\(spec.name), \(vessel.requiredDockCategory.shapeSpokenName) class, \(sector), \(status)")
                    .accessibilityAction(named: "Route to Matching \(vessel.requiredDockCategory.shapeSpokenName) Pier") {
                        model.voiceOverRouteVesselToMatchingDock(vessel.id)
                    }
                    .accessibilityAction(named: "Sound Half-Ahead Yield Horn") {
                        model.handleDoubleTappedVessel(vessel.id)
                    }
                    .accessibilityAction(named: "Sweep Brass Pelorus Beam Here") {
                        model.voiceOverAimPelorus(at: vessel.id)
                    }
            }
        }
        .allowsHitTesting(false)
    }

    private func compassSectorName(for pt: HarborMeterPoint) -> String {
        let ns = pt.z > 45 ? "North" : (pt.z < -45 ? "South" : "Central")
        let ew = pt.x > 45 ? "East" : (pt.x < -45 ? "West" : "")
        return "\(ns) \(ew) channel".replacingOccurrences(of: "  ", with: " ")
    }
}
