import SwiftUI
import PelorusCore

/// Archipelago Chart: lets players sail any of the 25 Kishōtenketsu Voyages, jump straight into
/// zero-fail Peaceful Tide on ANY of the 6 global harbors (so children never hit content walls!),
/// or play today's 100% offline calendar-seeded Daily Tide.
public struct MissionSelectView: View {
    @ObservedObject var model: PelorusAppModel
    let onLaunch: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var selectedHarborFilter: String?

    public init(model: PelorusAppModel, onLaunch: @escaping () -> Void) {
        self.model = model
        self.onLaunch = onLaunch
    }

    private var profile: FamilyPlayerProfile {
        model.activeProfile
    }

    private var visibleMissions: [StoryMission] {
        guard let hId = selectedHarborFilter else { return MissionCatalog.all }
        return MissionCatalog.all.filter { $0.harborId == hId }
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Mariner Stars & Rank Banner
                    HStack(spacing: 12) {
                        Image(systemName: profile.rank.sfSymbol)
                            .font(.title2)
                            .foregroundStyle(PelorusTheme.signalBrass)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(profile.name) · \(profile.rank.title)")
                                .font(.system(.headline, design: .rounded))
                                .foregroundStyle(PelorusTheme.warmSand)
                            Text("\(profile.totalMarinerStars) / \(MissionCatalog.all.count * 3) Mariner Stars Earned")
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(PelorusTheme.mutedMist)
                        }
                        Spacer()
                    }
                    .padding(14)
                    .background(PelorusTheme.panelGlass, in: RoundedRectangle(cornerRadius: 18))

                    // Offline Calendar-Seeded Daily Tide (Zero FOMO streak resets!)
                    let todayCode = DeterministicRNG.dailyDateCode()
                    let bestToday = profile.dailyBestScores[todayCode]
                    Button {
                        model.startDailyChallenge()
                        onLaunch()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "safari.fill")
                                .font(.title2)
                                .foregroundStyle(PelorusTheme.signalBrass)
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Today's Daily Tide · \(todayCode)")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                    .foregroundStyle(PelorusTheme.warmSand)
                                Text("3-minute deterministic harbor challenge — identical offline seed on every iPhone & iPad.")
                                    .font(.system(.caption, design: .rounded))
                                    .foregroundStyle(PelorusTheme.mutedMist)
                                    .multilineTextAlignment(.leading)
                                if let bestToday {
                                    Text("Today's Personal Best: \(bestToday) pts")
                                        .font(.system(.caption2, design: .rounded).weight(.bold))
                                        .foregroundStyle(PelorusTheme.signalSeafoam)
                                }
                            }
                            Spacer()
                            Image(systemName: "play.circle.fill")
                                .font(.title2)
                                .foregroundStyle(PelorusTheme.signalBrass)
                        }
                        .padding(14)
                        .background(PelorusTheme.panelGlass, in: RoundedRectangle(cornerRadius: 18))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .strokeBorder(PelorusTheme.signalBrass.opacity(0.45), lineWidth: 1.2)
                        )
                    }

                    // Instant Peaceful Tide Sanctuary Strip (Every Harbor Always Open to 5-Year-Olds!)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Peaceful Tide Sanctuaries (Zero Collisions · Any Harbor)")
                            .font(.system(.subheadline, design: .rounded).weight(.bold))
                            .foregroundStyle(PelorusTheme.warmSand)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(HarborWorldCatalog.all) { env in
                                    Button {
                                        model.startPeacefulHarbor(harborId: env.id)
                                        onLaunch()
                                    } label: {
                                        HStack(spacing: 6) {
                                            Image(systemName: "bell.and.waves.left.and.right.fill")
                                                .foregroundStyle(PelorusTheme.signalSeafoam)
                                            Text(env.name)
                                                .font(.system(.caption, design: .rounded).weight(.bold))
                                                .foregroundStyle(PelorusTheme.warmSand)
                                        }
                                        .padding(.horizontal, 14)
                                        .frame(minHeight: 40)
                                        .background(PelorusTheme.panelGlass, in: Capsule())
                                        .overlay(Capsule().strokeBorder(PelorusTheme.signalSeafoam.opacity(0.45), lineWidth: 1))
                                    }
                                }
                            }
                        }
                    }

                    // Filter Voyages by Harbor
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            Button {
                                selectedHarborFilter = nil
                            } label: {
                                Text("All 25 Voyages")
                                    .font(.system(.caption, design: .rounded).weight(.bold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(
                                        selectedHarborFilter == nil ? PelorusTheme.signalBrass : PelorusTheme.panelGlass,
                                        in: Capsule()
                                    )
                                    .foregroundStyle(selectedHarborFilter == nil ? PelorusTheme.abyssInk : PelorusTheme.warmSand)
                            }
                            ForEach(HarborWorldCatalog.all) { env in
                                Button {
                                    selectedHarborFilter = env.id
                                } label: {
                                    Text(env.name)
                                        .font(.system(.caption, design: .rounded).weight(.bold))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            selectedHarborFilter == env.id ? PelorusTheme.signalBrass : PelorusTheme.panelGlass,
                                            in: Capsule()
                                        )
                                        .foregroundStyle(selectedHarborFilter == env.id ? PelorusTheme.abyssInk : PelorusTheme.warmSand)
                                }
                            }
                        }
                    }

                    // 25 Handcrafted Kishōtenketsu Voyages
                    VStack(spacing: 12) {
                        ForEach(visibleMissions) { mission in
                            let earnedStars = profile.missionStars[mission.id] ?? 0
                            let harborName = HarborWorldCatalog.harbor(forId: mission.harborId).name

                            Button {
                                model.startMission(mission)
                                onLaunch()
                            } label: {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Label(harborName, systemImage: mission.weather.sfSymbol)
                                            .font(.system(.caption, design: .rounded).weight(.bold))
                                            .foregroundStyle(PelorusTheme.signalSeafoam)
                                        Spacer()
                                        HStack(spacing: 3) {
                                            ForEach(1...3, id: \.self) { s in
                                                Image(systemName: s <= earnedStars ? "star.fill" : "star")
                                                    .font(.caption)
                                                    .foregroundStyle(s <= earnedStars ? PelorusTheme.signalBrass : PelorusTheme.mutedMist.opacity(0.4))
                                            }
                                        }
                                    }

                                    Text(mission.title)
                                        .font(.system(.headline, design: .rounded))
                                        .foregroundStyle(PelorusTheme.warmSand)

                                    Text(mission.storyHook)
                                        .font(.system(.caption, design: .rounded))
                                        .foregroundStyle(PelorusTheme.mutedMist)
                                        .multilineTextAlignment(.leading)

                                    HStack(spacing: 12) {
                                        Label("\(mission.durationMinutes)m", systemImage: "clock")
                                        Label(mission.timeOfDay.rawValue, systemImage: mission.timeOfDay.sfSymbol)
                                        Label("Goal: \(mission.targetGoalCount)", systemImage: "flag.checkered")
                                    }
                                    .font(.system(.caption2, design: .rounded))
                                    .foregroundStyle(PelorusTheme.mutedMist)
                                }
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(PelorusTheme.panelGlass, in: RoundedRectangle(cornerRadius: 18))
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(PelorusTheme.abyssInk.ignoresSafeArea())
            .navigationTitle("Archipelago Chart")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Resume") { dismiss() }
                        .fontWeight(.bold)
                }
            }
        }
    }
}
