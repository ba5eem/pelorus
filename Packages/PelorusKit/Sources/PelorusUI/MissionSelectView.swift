import SwiftUI
import PelorusCore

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
                    // Career Rank Progress Card (Cadet -> Admiral)
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: profile.rank.sfSymbol)
                                .font(.title2)
                                .foregroundStyle(PelorusTheme.signalBrass)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Career Rank: \(profile.rank.title)")
                                    .font(.headline)
                                Text(profile.rank.summary)
                                    .font(.caption)
                                    .foregroundStyle(PelorusTheme.mutedMist)
                            }
                            Spacer()
                            Text("\(profile.careerXP) XP")
                                .font(.subheadline.monospacedDigit().weight(.bold))
                                .foregroundStyle(PelorusTheme.signalSeafoam)
                        }
                    }
                    .padding(14)
                    .background(PelorusTheme.panelGlass, in: RoundedRectangle(cornerRadius: 16))

                    // Offline Calendar-Seeded Daily Challenge
                    let todayCode = DeterministicRNG.dailyDateCode()
                    let bestToday = profile.dailyBestScores[todayCode]
                    Button {
                        model.startDailyChallenge()
                        onLaunch()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "calendar.badge.clock")
                                .font(.title2)
                                .foregroundStyle(PelorusTheme.signalVermilion)
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Offline Daily Challenge · \(todayCode)")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(PelorusTheme.warmSand)
                                Text("Identical deterministic harbor seed on every iPhone & iPad today — zero internet needed.")
                                    .font(.caption)
                                    .foregroundStyle(PelorusTheme.mutedMist)
                                    .multilineTextAlignment(.leading)
                                if let bestToday {
                                    Text("Today's Best: \(bestToday) pts")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(PelorusTheme.signalBrass)
                                }
                            }
                            Spacer()
                            Image(systemName: "play.circle.fill")
                                .font(.title2)
                                .foregroundStyle(PelorusTheme.signalVermilion)
                        }
                        .padding(14)
                        .background(PelorusTheme.panelGlass, in: RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(PelorusTheme.signalVermilion.opacity(0.45), lineWidth: 1)
                        )
                    }

                    // 6 Global Maritime Worlds Filter Strip
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Explore the World (6 Handcrafted Harbors)")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(PelorusTheme.warmSand)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                Button {
                                    selectedHarborFilter = nil
                                } label: {
                                    Text("All Worlds")
                                        .font(.caption.weight(.semibold))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            selectedHarborFilter == nil ? PelorusTheme.signalPelagic : PelorusTheme.panelGlass,
                                            in: Capsule()
                                        )
                                        .foregroundStyle(.white)
                                }

                                ForEach(HarborWorldCatalog.all) { env in
                                    let unlocked = profile.rank >= env.unlockRank
                                    Button {
                                        selectedHarborFilter = env.id
                                    } label: {
                                        HStack(spacing: 5) {
                                            Image(systemName: unlocked ? "mappin.and.ellipse" : "lock.fill")
                                            Text(env.name)
                                                .font(.caption.weight(.semibold))
                                        }
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            selectedHarborFilter == env.id ? PelorusTheme.signalPelagic : PelorusTheme.panelGlass,
                                            in: Capsule()
                                        )
                                        .foregroundStyle(unlocked ? .white : .gray)
                                    }
                                }
                            }
                        }
                    }

                    // Story & Skill Missions List
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Story & Harbor Missions (\(visibleMissions.count))")
                            .font(.subheadline.weight(.bold))

                        ForEach(visibleMissions) { mission in
                            let stars = profile.missionStars[mission.id] ?? 0
                            let harbor = HarborWorldCatalog.harbor(forId: mission.harborId)
                            Button {
                                model.startMission(mission)
                                onLaunch()
                            } label: {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Image(systemName: mission.mode.sfSymbol)
                                            .foregroundStyle(PelorusTheme.signalBrass)
                                        Text(mission.title)
                                            .font(.headline)
                                            .foregroundStyle(PelorusTheme.warmSand)
                                        Spacer()
                                        HStack(spacing: 2) {
                                            ForEach(1...3, id: \.self) { idx in
                                                Image(systemName: idx <= stars ? "star.fill" : "star")
                                                    .font(.caption2)
                                                    .foregroundStyle(PelorusTheme.signalBrass)
                                            }
                                        }
                                    }

                                    Text(mission.storyHook)
                                        .font(.caption)
                                        .foregroundStyle(PelorusTheme.mutedMist)
                                        .multilineTextAlignment(.leading)

                                    HStack(spacing: 12) {
                                        Label(harbor.name, systemImage: "globe.americas.fill")
                                        Label(mission.mode.rawValue, systemImage: mission.mode.sfSymbol)
                                        Label("\(mission.difficulty.rawValue) · \(mission.durationMinutes) min", systemImage: "clock")
                                    }
                                    .font(.caption2)
                                    .foregroundStyle(PelorusTheme.signalPelagic)
                                }
                                .padding(14)
                                .background(PelorusTheme.panelGlass, in: RoundedRectangle(cornerRadius: 16))
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(PelorusTheme.abyssInk.ignoresSafeArea())
            .navigationTitle("Missions & Worlds")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
