import SwiftUI



enum MissionStep {
    case intro
    case flashcards
    case game
}

struct LogicMissionView: View {
    let onComplete: () -> Void
    var onPrestigeBonus: (() -> Void)? = nil

    @StateObject private var viewModel = LogicMissionViewModel()

    @State private var currentStep: MissionStep = .intro
    @State private var showFlashcardsFromGame = false

    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            switch currentStep {
            case .intro:
                AdeleMissionIntroView(onStartLearning: {
                    withAnimation(.easeInOut(duration: 0.6)) {
                        currentStep = .flashcards
                    }
                })
                .transition(.opacity)

            case .flashcards:
                LogicFlashcardsView(onStartGame: {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        currentStep = .game
                    }
                })
                .transition(.move(edge: .trailing).combined(with: .opacity))
                .overlay(alignment: .topLeading) {
                    Button {
                        HapticManager.shared.playTap()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(AppTheme.Colors.textPrimary.opacity(0.5))
                            .frame(width: 38, height: 38)
                            .background(Color.white.opacity(0.85))
                            .clipShape(Circle())
                            .shadow(color: Color.black.opacity(0.06), radius: 4, y: 2)
                    }
                    .padding(.leading, 20)
                    .padding(.top, 10)
                }

            case .game:
                LogicBoardView(
                    viewModel: viewModel,
                    onShowFlashcards: { showFlashcardsFromGame = true },
                    onComplete: { onComplete(); dismiss() },
                    onCompleteWithBonus: { onPrestigeBonus?(); onComplete(); dismiss() },
                    onDismiss: { dismiss() }
                )
                .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .sheet(isPresented: $showFlashcardsFromGame) {
            LogicFlashcardsView(onStartGame: {
                showFlashcardsFromGame = false
            })
        }
    }
}
