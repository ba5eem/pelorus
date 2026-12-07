import SwiftUI
import PelorusCore

/// Toy-first root view: opens directly (<1.5s) onto a sunlit, playable harbor diorama
/// with zero blocking title menus, bottom gesture protection, and <50ms interruption autosave.
public struct PelorusRootView: View {
    @StateObject private var model = PelorusAppModel()
    @Environment(\.scenePhase) private var scenePhase
    @State private var activeSheet: ActiveSheet?

    public enum ActiveSheet: String, Identifiable {
        case archipelago
        case logbook
        case sandboxAndFamily
        public var id: String { rawValue }
    }

    public init() {}

    public var body: some View {
        ZStack {
            // 92%+ Unobstructed Living 3D Ocean Diorama
            HarborViewport(model: model)

            // Diegetic Perimeter Instruments & Brass Pelorus Arc
            GameHUDView(
                model: model,
                onOpenArchipelago: {
                    model.isPaused = true
                    activeSheet = .archipelago
                },
                onOpenLogbook: {
                    model.isPaused = true
                    activeSheet = .logbook
                },
                onOpenSandboxAndFamily: {
                    model.isPaused = true
                    activeSheet = .sandboxAndFamily
                }
            )
        }
        .defersSystemGestures(on: .bottom)
        .onChange(of: scenePhase) { _, nextPhase in
            model.handleScenePhaseChange(nextPhase)
        }
        .sheet(item: $activeSheet, onDismiss: {
            OfflineReadAloudNarrator.shared.stop()
            if !model.isInterruptedResumeCushion {
                model.isPaused = false
            }
        }) { sheet in
            switch sheet {
            case .archipelago:
                MissionSelectView(model: model) {
                    activeSheet = nil
                }
            case .logbook:
                VesselEncyclopediaView(model: model)
            case .sandboxAndFamily:
                SandboxBuilderView(model: model) {
                    activeSheet = nil
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
