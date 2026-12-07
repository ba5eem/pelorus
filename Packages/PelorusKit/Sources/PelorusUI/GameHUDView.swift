import SwiftUI
import PelorusCore

public struct GameHUDView: View {
    @ObservedObject var model: PelorusAppModel

    private var kidsMode: Bool {
        model.activeProfile.kidsIconOnlyMode
    }

    public init(model: PelorusAppModel) {
        self.model = model
    }

    public var body: some View {
        ZStack {
            VStack(spacing: 10) {
                // Top Floating Instrument Bar
                HStack(spacing: 10) {
                    Button {
                        model.returnToTitleOcean()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.subheadline.weight(.bold))
                            .padding(10)
                            .background(PelorusTheme.panelGlass, in: Circle())
                    }
                    .accessibilityLabel("Return to Home Ocean")

                    // 3-Perspective Switcher (Classic / Tower 360° / Tabletop AR)
                    HStack(spacing: 4) {
                        ForEach(ViewingPerspective.allCases) { p in
                            Button {
                                model.perspective = p
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: p.sfSymbol)
                                    if !kidsMode && model.perspective == p {
                                        Text(p.rawValue)
                                            .font(.caption2.weight(.bold))
                                    }
                                }
                                .padding(.horizontal, 9)
                                .padding(.vertical, 6)
                                .background(
                                    model.perspective == p ? PelorusTheme.signalVermilion : Color.clear,
                                    in: Capsule()
                                )
                            }
                        }
                    }
                    .padding(3)
                    .background(PelorusTheme.panelGlass, in: Capsule())

                    Spacer()

                    // Score / Goal Pill
                    HStack(spacing: 8) {
                        Image(systemName: model.mode.sfSymbol)
                            .foregroundStyle(PelorusTheme.signalBrass)
                        if model.mode == .explorer && model.isEndlessSandbox {
                            Text("\(model.activeProfile.discoveredVesselIds.count)/\(VesselCatalog.all.count)")
                                .font(.footnote.monospacedDigit().weight(.bold))
                        } else if !model.isEndlessSandbox {
                            Text("\(model.completedObjectives)/\(model.targetObjectives)")
                                .font(.footnote.monospacedDigit().weight(.bold))
                        }
                        if !kidsMode && model.mode != .explorer {
                            Text("· \(model.score) pts")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(PelorusTheme.mutedMist)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(PelorusTheme.panelGlass, in: Capsule())

                    Button {
                        model.isPaused.toggle()
                    } label: {
                        Image(systemName: model.isPaused ? "play.fill" : "pause.fill")
                            .font(.subheadline.weight(.semibold))
                            .padding(10)
                            .background(PelorusTheme.panelGlass, in: Circle())
                    }
                    .accessibilityLabel(model.isPaused ? "Resume" : "Pause")
                }
                .foregroundStyle(PelorusTheme.warmSand)
                .padding(.horizontal, 16)
                .padding(.top, 8)

                // Restrained Story / Telemetry Status Banner
                if !kidsMode && !model.statusBanner.isEmpty {
                    HStack(spacing: 8) {
                        if !model.warnings.isEmpty {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(PelorusTheme.signalVermilion)
                        }
                        Text(model.statusBanner)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(PelorusTheme.warmSand)
                            .lineLimit(2)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(PelorusTheme.panelGlass, in: Capsule())
                    .padding(.horizontal, 16)
                }

                // Quick Atmosphere Controls in Explorer / Sandbox + Radar Filters in Command Center
                if model.isEndlessSandbox || model.mode == .explorer {
                    HStack(spacing: 8) {
                        ForEach(TimeOfDay.allCases) { t in
                            Button {
                                model.setEnvironmentTime(t)
                            } label: {
                                Image(systemName: t.sfSymbol)
                                    .font(.caption)
                                    .padding(7)
                                    .background(
                                        model.timeOfDay == t ? PelorusTheme.signalBrass : PelorusTheme.panelGlass,
                                        in: Circle()
                                    )
                            }
                        }
                        Divider().frame(height: 16)
                        ForEach(WeatherCondition.allCases) { w in
                            Button {
                                model.setEnvironmentWeather(w)
                            } label: {
                                Image(systemName: w.sfSymbol)
                                    .font(.caption)
                                    .padding(7)
                                    .background(
                                        model.weather == w ? PelorusTheme.signalPelagic : PelorusTheme.panelGlass,
                                        in: Circle()
                                    )
                            }
                        }
                    }
                    .foregroundStyle(PelorusTheme.warmSand)
                } else if model.mode == .commandCenter {
                    HStack(spacing: 8) {
                        Button {
                            model.toggleThreeMileFilter()
                        } label: {
                            Label(
                                model.enforceThreeMileFilter ? "3-Mi Filter: ON" : "3-Mi Filter: OFF",
                                systemImage: "scope"
                            )
                            .font(.caption2.monospaced().weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                model.enforceThreeMileFilter ? PelorusTheme.signalPelagic : PelorusTheme.panelGlass,
                                in: Capsule()
                            )
                        }

                        Button {
                            model.toggleShardScanner()
                        } label: {
                            Label(
                                model.ituShardScannerEnabled ? "14-Shard DB: ON" : "14-Shard DB: OFF",
                                systemImage: "cylinder.split.1x2.fill"
                            )
                            .font(.caption2.monospaced().weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                model.ituShardScannerEnabled ? PelorusTheme.signalBrass : PelorusTheme.panelGlass,
                                in: Capsule()
                            )
                        }
                    }
                    .foregroundStyle(PelorusTheme.warmSand)
                }

                Spacer()

                // Contextual Bottom Vessel Inspector & Mode Controls
                if let vessel = model.selectedVessel {
                    SelectedVesselCard(model: model, vessel: vessel, kidsMode: kidsMode)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 12)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }

            // Mission Complete Celebration Modal
            if case .victory(let stars, let summary) = model.outcome {
                VictoryOverlayCard(
                    stars: stars,
                    summary: summary,
                    onReplay: {
                        if let mission = model.engine.activeMission {
                            model.startMission(mission)
                        } else {
                            model.startDailyChallenge()
                        }
                    },
                    onHome: {
                        model.returnToTitleOcean()
                    }
                )
            }
        }
    }
}

private struct SelectedVesselCard: View {
    @ObservedObject var model: PelorusAppModel
    let vessel: SimVesselEntity
    let kidsMode: Bool

    var body: some View {
        let spec = VesselCatalog.spec(forId: vessel.specId)
        let decoded = AisCodec.decodeSentence(vessel.latestNmeaSentence)
        let shard = AisCodec.resolveShard(forMMSI: vessel.mmsi)

        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: spec.sfSymbol)
                    .font(.title2)
                    .foregroundStyle(PelorusTheme.color(for: vessel.requiredDockCategory))

                if !kidsMode {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(model.mode == .commandCenter && !model.ituShardScannerEnabled ? "MMSI \(vessel.mmsi)" : "\(vessel.vesselCallsign) · \(spec.name)")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(PelorusTheme.warmSand)
                            if vessel.state == .disabledDrifting {
                                Text("SOS")
                                    .font(.caption2.weight(.heavy))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(PelorusTheme.signalVermilion, in: Capsule())
                            }
                        }
                        Text(model.mode == .explorer ? spec.kidSummary : "HDG \(Int(vessel.headingDegrees))° (\(GeospatialMath.toCompass16(vessel.headingDegrees))) · \(String(format: "%.1f", vessel.speedKnots)) kt · \(shard.countryFlag)")
                            .font(.caption)
                            .foregroundStyle(PelorusTheme.mutedMist)
                            .lineLimit(2)
                    }
                }

                Spacer()

                Button {
                    MaritimeSoundEngine.shared.play(.shipHorn(fundamentalHz: spec.hornFundamentalHz))
                } label: {
                    Image(systemName: "speaker.wave.3.fill")
                        .padding(9)
                        .background(Color.white.opacity(0.12), in: Circle())
                }
                .accessibilityLabel("Sound Ship Horn")
            }

            // Mode-Specific Action Controls
            switch model.mode {
            case .explorer:
                EmptyView()

            case .coastGuard:
                if vessel.state == .disabledDrifting {
                    Button {
                        model.dispatchRescueToSelected()
                    } label: {
                        HStack {
                            Image(systemName: "lifepreserver.fill")
                            if !kidsMode {
                                Text("Dispatch Coast Guard Cutter")
                                    .fontWeight(.bold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(PelorusTheme.signalVermilion, in: RoundedRectangle(cornerRadius: 10))
                        .foregroundStyle(.white)
                    }
                }

            case .harborMaster:
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(model.harbor.docks) { dock in
                            let matches = dock.category == vessel.requiredDockCategory
                            Button {
                                model.handleTappedDock(dock.id)
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: dock.category.sfSymbol)
                                    if !kidsMode {
                                        Text(dock.name)
                                            .font(.caption.weight(.semibold))
                                    }
                                }
                                .padding(.horizontal, 11)
                                .padding(.vertical, 8)
                                .background(
                                    matches
                                        ? PelorusTheme.color(for: dock.category)
                                        : Color.white.opacity(0.10),
                                    in: RoundedRectangle(cornerRadius: 9)
                                )
                                .foregroundStyle(.white)
                            }
                        }
                    }
                }

            case .commandCenter:
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Circle()
                            .fill(decoded?.validChecksum == true ? PelorusTheme.signalSeafoam : PelorusTheme.signalVermilion)
                            .frame(width: 8, height: 8)
                        Text(vessel.latestNmeaSentence)
                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                            .foregroundStyle(PelorusTheme.warmSand)
                            .lineLimit(1)
                    }

                    HStack(spacing: 10) {
                        Button {
                            model.submitCommandVerdictForSelected(markAsReal: true)
                        } label: {
                            Label("Clear Valid Ship", systemImage: "checkmark.shield.fill")
                                .font(.caption.weight(.bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .background(PelorusTheme.signalSeafoam, in: RoundedRectangle(cornerRadius: 9))
                                .foregroundStyle(.black)
                        }

                        Button {
                            model.submitCommandVerdictForSelected(markAsReal: false)
                        } label: {
                            Label("Flag Ghost (*FF)", systemImage: "waveform.badge.exclamationmark")
                                .font(.caption.weight(.bold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .background(PelorusTheme.signalVermilion, in: RoundedRectangle(cornerRadius: 9))
                                .foregroundStyle(.white)
                        }
                    }
                }
            }
        }
        .padding(14)
        .background(PelorusTheme.panelGlass, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.15), lineWidth: 1)
        )
    }
}

private struct VictoryOverlayCard: View {
    let stars: Int
    let summary: String
    let onReplay: () -> Void
    let onHome: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 8) {
                ForEach(1...3, id: \.self) { idx in
                    Image(systemName: idx <= stars ? "star.fill" : "star")
                        .font(.largeTitle)
                        .foregroundStyle(PelorusTheme.signalBrass)
                }
            }
            Text("Watch Complete")
                .font(.title2.weight(.bold))
                .foregroundStyle(PelorusTheme.warmSand)
            Text(summary)
                .font(.subheadline)
                .foregroundStyle(PelorusTheme.mutedMist)
                .multilineTextAlignment(.center)

            HStack(spacing: 12) {
                Button(action: onHome) {
                    Text("Harbor Map")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                }
                Button(action: onReplay) {
                    Text("Sail Again")
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(PelorusTheme.signalVermilion, in: RoundedRectangle(cornerRadius: 12))
                }
            }
            .foregroundStyle(.white)
        }
        .padding(24)
        .frame(maxWidth: 360)
        .background(PelorusTheme.abyssInk.opacity(0.95), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(PelorusTheme.signalBrass.opacity(0.5), lineWidth: 1.5)
        )
        .padding(24)
    }
}
