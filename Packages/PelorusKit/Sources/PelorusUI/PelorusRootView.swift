import SwiftUI
import PelorusCore

public struct PelorusRootView: View {
    @StateObject private var model = PelorusAppModel()
    @State private var activeSheet: ActiveSheet?

    public enum ActiveSheet: String, Identifiable {
        case missions
        case encyclopedia
        case sandbox
        case familyAndAbout
        public var id: String { rawValue }
    }

    public init() {}

    public var body: some View {
        ZStack {
            // The living 3D ocean is ALWAYS the main canvas
            HarborViewport(model: model)

            if model.isInActiveSession {
                GameHUDView(model: model)
                    .transition(.opacity)
            } else {
                TitleOceanOverlay(model: model, activeSheet: $activeSheet)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.28), value: model.isInActiveSession)
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .missions:
                MissionSelectView(model: model) {
                    activeSheet = nil
                }
            case .encyclopedia:
                VesselEncyclopediaView(model: model)
            case .sandbox:
                SandboxBuilderView(model: model) {
                    activeSheet = nil
                }
            case .familyAndAbout:
                FamilyAndAboutView(model: model)
            }
        }
        .preferredColorScheme(.dark)
    }
}

private struct TitleOceanOverlay: View {
    @ObservedObject var model: PelorusAppModel
    @Binding var activeSheet: PelorusRootView.ActiveSheet?

    private var kidsMode: Bool {
        model.activeProfile.kidsIconOnlyMode
    }

    var body: some View {
        VStack(spacing: 16) {
            // Top Restrained Bar: Profile + Perspective + Sound + Kids Mode
            HStack(spacing: 10) {
                Button {
                    activeSheet = .familyAndAbout
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: model.activeProfile.avatarSymbol)
                            .foregroundStyle(PelorusTheme.signalBrass)
                        if !kidsMode {
                            VStack(alignment: .leading, spacing: 1) {
                                Text(model.activeProfile.name)
                                    .font(.footnote.weight(.bold))
                                Text(model.activeProfile.rank.title)
                                    .font(.caption2)
                                    .foregroundStyle(PelorusTheme.mutedMist)
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(PelorusTheme.panelGlass, in: Capsule())
                }

                Spacer()

                // Quick Perspective Switcher right on the living title ocean
                HStack(spacing: 4) {
                    ForEach(ViewingPerspective.allCases) { p in
                        Button {
                            model.perspective = p
                        } label: {
                            Image(systemName: p.sfSymbol)
                                .font(.footnote.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .background(
                                    model.perspective == p ? PelorusTheme.signalVermilion : Color.clear,
                                    in: Capsule()
                                )
                        }
                    }
                }
                .padding(4)
                .background(PelorusTheme.panelGlass, in: Capsule())

                Button {
                    model.toggleKidsIconMode()
                } label: {
                    Image(systemName: kidsMode ? "figure.and.child.holdinghands" : "textformat.abc")
                        .font(.footnote.weight(.semibold))
                        .padding(10)
                        .background(
                            kidsMode ? PelorusTheme.signalSeafoam : PelorusTheme.panelGlass,
                            in: Circle()
                        )
                }
                .accessibilityLabel("Toggle Kids Icon Mode")

                Button {
                    model.toggleSound()
                } label: {
                    Image(systemName: model.appState.soundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .font(.footnote.weight(.semibold))
                        .padding(10)
                        .background(PelorusTheme.panelGlass, in: Circle())
                }
                .accessibilityLabel("Toggle Sound")
            }
            .foregroundStyle(PelorusTheme.warmSand)
            .padding(.horizontal, 18)
            .padding(.top, 8)

            // Monument-Valley-style Restrained Brand Title
            VStack(spacing: 6) {
                Text("PELORUS")
                    .font(.system(size: 40, weight: .light, design: .serif))
                    .tracking(7)
                    .foregroundStyle(PelorusTheme.warmSand)
                    .shadow(color: .black.opacity(0.45), radius: 10, y: 4)

                if !kidsMode {
                    Text("The ocean is your playground · by Cyclebyte")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(PelorusTheme.warmSand.opacity(0.88))
                        .shadow(color: .black.opacity(0.5), radius: 6, y: 2)
                }
            }
            .padding(.top, 8)

            Spacer()

            // Four Ways to Play
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(GameMode.allCases) { gameMode in
                        Button {
                            model.startQuickMode(gameMode, harborId: model.harbor.id)
                        } label: {
                            VStack(alignment: kidsMode ? .center : .leading, spacing: 8) {
                                HStack {
                                    Image(systemName: gameMode.sfSymbol)
                                        .font(.system(size: kidsMode ? 32 : 22, weight: .semibold))
                                        .foregroundStyle(modeAccent(gameMode))
                                    if !kidsMode {
                                        Spacer()
                                        Image(systemName: "play.fill")
                                            .font(.caption)
                                            .foregroundStyle(PelorusTheme.warmSand.opacity(0.7))
                                    }
                                }

                                if !kidsMode {
                                    Text(gameMode.rawValue)
                                        .font(.headline)
                                        .foregroundStyle(PelorusTheme.warmSand)
                                    Text(gameMode.subtitle)
                                        .font(.caption)
                                        .foregroundStyle(PelorusTheme.mutedMist)
                                        .lineLimit(3)
                                        .multilineTextAlignment(.leading)
                                }
                            }
                            .frame(width: kidsMode ? 96 : 210, height: kidsMode ? 88 : 132)
                            .padding(14)
                            .background(PelorusTheme.panelGlass, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .stroke(Color.white.opacity(0.14), lineWidth: 1)
                            )
                        }
                    }
                }
                .padding(.horizontal, 18)
            }

            // Bottom Navigation Dock: Missions, Vessel Collection, Sandbox, Family & Open Source
            HStack(spacing: 10) {
                BottomMenuPill(
                    symbol: "map.fill",
                    label: kidsMode ? nil : "Missions & World",
                    accent: PelorusTheme.signalVermilion
                ) {
                    activeSheet = .missions
                }

                BottomMenuPill(
                    symbol: "book.closed.fill",
                    label: kidsMode ? nil : "Ships (\(model.activeProfile.discoveredVesselIds.count)/\(VesselCatalog.all.count))",
                    accent: PelorusTheme.signalBrass
                ) {
                    activeSheet = .encyclopedia
                }

                BottomMenuPill(
                    symbol: "slider.horizontal.3",
                    label: kidsMode ? nil : "Sandbox",
                    accent: PelorusTheme.signalPelagic
                ) {
                    activeSheet = .sandbox
                }

                BottomMenuPill(
                    symbol: "person.2.fill",
                    label: kidsMode ? nil : "Family",
                    accent: PelorusTheme.signalSeafoam
                ) {
                    activeSheet = .familyAndAbout
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 12)
        }
    }

    private func modeAccent(_ m: GameMode) -> Color {
        switch m {
        case .explorer: return PelorusTheme.signalSeafoam
        case .coastGuard: return PelorusTheme.signalVermilion
        case .harborMaster: return PelorusTheme.signalBrass
        case .commandCenter: return PelorusTheme.signalPelagic
        }
    }
}

private struct BottomMenuPill: View {
    let symbol: String
    let label: String?
    let accent: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: symbol)
                    .foregroundStyle(accent)
                if let label {
                    Text(label)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(PelorusTheme.warmSand)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .padding(.horizontal, 8)
            .background(PelorusTheme.panelGlass, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
        }
    }
}
