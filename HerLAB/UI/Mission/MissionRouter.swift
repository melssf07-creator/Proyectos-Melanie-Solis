import SwiftUI

// ═══════════════════════════════════════════════════════════════
// MARK: - MissionRouter
// ═══════════════════════════════════════════════════════════════

struct MissionRouter {
    @ViewBuilder
    static func destination(for module: LabModule, gameManager: GamificationManager) -> some View {
        switch module.id {
        case "programacion":
            ProgrammingLabView(gameManager: gameManager)

        case "circuitos":
            LogicMissionView(
                onComplete: { gameManager.completeLesson(labID: "circuitos") },
                onPrestigeBonus: { gameManager.addXP(500) }
            )

        default:
            LabComingSoonView(module: module)
        }
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - ProgrammingLabView (Mission 01)
// ═══════════════════════════════════════════════════════════════

struct ProgrammingLabView: View {
    @ObservedObject var gameManager: GamificationManager
    @Environment(\.dismiss) var dismiss

    var body: some View {
        SpaceMissionIntroView {
            gameManager.completeLesson(labID: "programacion")
            dismiss()
        }
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - LabComingSoonView (Clean Lab Theme)
// ═══════════════════════════════════════════════════════════════

struct LabComingSoonView: View {
    let module: LabModule
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            CleanBackgroundView()

            VStack(spacing: 24) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(module.color.opacity(0.1))
                        .frame(width: 120, height: 120)
                    Image(systemName: module.icon)
                        .font(.system(size: 50))
                        .foregroundStyle(module.color.opacity(0.6))
                }

                Text(module.title)
                    .font(AppTheme.Fonts.headerLarge)
                    .foregroundStyle(AppTheme.Colors.textPrimary)

                Text("Coming Soon!")
                    .font(AppTheme.Fonts.body)
                    .foregroundStyle(AppTheme.Colors.textSecondary)

                Text("Great things are being built for you.")
                    .font(AppTheme.Fonts.caption)
                    .foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.6))
                    .italic()

                Spacer()

                PrimaryButton(title: "Back to Map", icon: "map.fill", color: module.color) {
                    dismiss()
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }
        }
    }
}
