import SwiftUI
import Combine

// ═══════════════════════════════════════════════════════════════
// MARK: - LogicMissionViewModel
// ═══════════════════════════════════════════════════════════════
//
// MANUAL VERIFY SYSTEM:
// • placeGate() only stores the gate — NO auto-validation
// • isPowerOn controls the lightbulb — starts OFF
// • verifyCircuit() is the ONLY way to validate
// • Motivational feedback on incorrect attempts

enum LogicGate: String, CaseIterable, Identifiable {
    case AND, OR, NOT

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .AND: return "gate_and"
        case .OR:  return "gate_or"
        case .NOT: return "gate_not"
        }
    }

    var sfSymbol: String {
        switch self {
        case .AND: return "arrow.triangle.merge"
        case .OR:  return "arrow.triangle.branch"
        case .NOT: return "exclamationmark.triangle"
        }
    }

    var label: String {
        switch self {
        case .AND: return "AND"
        case .OR:  return "OR"
        case .NOT: return "NOT"
        }
    }

    var color: Color {
        switch self {
        case .AND: return AppTheme.Colors.vibrantCyan
        case .OR:  return AppTheme.Colors.vibrantLilac
        case .NOT: return AppTheme.Colors.vibrantPink
        }
    }

    func evaluate(a: Bool, b: Bool) -> Bool {
        switch self {
        case .AND: return a && b
        case .OR:  return a || b
        case .NOT: return !a
        }
    }
}

struct LogicChallenge: Identifiable {
    let id = UUID()
    let instruction: String
    let requiredGate: LogicGate
    let targetOutput: Bool
    let initialA: Bool
    let initialB: Bool
}

@MainActor
class LogicMissionViewModel: ObservableObject {

    // ── Inputs ──
    @Published var inputA: Bool = false
    @Published var inputB: Bool = false

    // ── Gate placed in slot ──
    @Published var placedGate: LogicGate? = nil

    // ── Computed output (display only, NOT for lightbulb) ──
    var output: Bool? {
        guard let gate = placedGate else { return nil }
        return gate.evaluate(a: inputA, b: inputB)
    }

    // ── Manual verify system ──
    @Published var isPowerOn: Bool = false
    @Published var isCorrect: Bool = false
    @Published var showSuccess: Bool = false
    @Published var missionComplete: Bool = false

    // ── Feedback ──
    @Published var showFeedbackMessage: Bool = false
    @Published var feedbackMessage: String = ""

    private let encouragements = [
        "Engineers learn by trying. Give it another shot!",
        "Mistakes are just data. Try again!",
        "Not quite — think about what each gate does.",
        "Almost! Check the truth table and try once more.",
        "Science is all about experimenting. Keep going!",
        "Every wrong answer gets you closer to the right one!",
        "That's not it, but you're thinking like a scientist!"
    ]

    // ── Prestige ──
    @Published var showPrestigeHook: Bool = false
    @Published var showMasterNode: Bool = false

    // ── Ghost hand ──
    @Published var showGhostHand: Bool = false
    private var ghostTimer: Timer?

    @Published var currentChallengeIndex: Int = 0

    let challenges: [LogicChallenge] = [
        LogicChallenge(
            instruction: "Ada needs both signals to be active!\nWhich gate do you need?",
            requiredGate: .AND, targetOutput: true,
            initialA: true, initialB: true
        ),
        LogicChallenge(
            instruction: "Just one active signal is enough\nto turn on the receiver!",
            requiredGate: .OR, targetOutput: true,
            initialA: false, initialB: true
        ),
        LogicChallenge(
            instruction: "Oh no, the signal is backwards!\nYou need to flip it so it turns off.",
            requiredGate: .NOT, targetOutput: false,
            initialA: true, initialB: false
        )
    ]

    var currentChallenge: LogicChallenge { challenges[currentChallengeIndex] }
    var totalChallenges: Int { challenges.count }

    // ══════════════════════════════════════════════════════════
    // MARK: - Actions
    // ══════════════════════════════════════════════════════════

    /// Places gate — does NOT validate. Lightbulb stays OFF.
    func placeGate(_ gate: LogicGate) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            placedGate = gate
            isPowerOn = false
            isCorrect = false
            showFeedbackMessage = false
        }
        cancelGhostHand()
    }

    /// Removes gate from slot.
    func removeGate() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            placedGate = nil
            isPowerOn = false
            isCorrect = false
            showFeedbackMessage = false
        }
    }

    /// MANUAL VERIFY — the ONLY way to turn on the lightbulb.
    func verifyCircuit() {
        guard let gate = placedGate else { return }

        let result = gate.evaluate(a: inputA, b: inputB)
        let expected = currentChallenge.targetOutput
        let correct = (gate == currentChallenge.requiredGate && result == expected)

        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isCorrect = correct

            if correct {
                isPowerOn = true
                showSuccess = true
                showFeedbackMessage = false
                HapticManager.shared.playSuccess()
            } else {
                isPowerOn = false
                showSuccess = false
                feedbackMessage = encouragements.randomElement() ?? "Try again!"
                showFeedbackMessage = true
                HapticManager.shared.notification(.warning)
            }
        }
    }

    /// Called when toggles change — resets verification state.
    func checkAnswer() {
        if placedGate != nil {
            withAnimation {
                isPowerOn = false
                isCorrect = false
                showSuccess = false
                showFeedbackMessage = false
            }
        }
    }

    /// Advance to next challenge.
    func advanceToNext() {
        if currentChallengeIndex + 1 < challenges.count {
            withAnimation(.easeInOut(duration: 0.5)) {
                currentChallengeIndex += 1
                loadChallenge()
            }
            startGhostHandTimer()
        } else {
            HapticManager.shared.playLevelUp()
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                showPrestigeHook = true
            }
        }
    }

    func acceptPrestigeChallenge() {
        withAnimation(.easeInOut(duration: 0.5)) {
            showPrestigeHook = false; showMasterNode = true
        }
    }

    func declinePrestigeChallenge() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            showPrestigeHook = false; missionComplete = true
        }
    }

    func completeMasterNode() {
        withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
            showMasterNode = false; missionComplete = true
        }
    }

    func loadChallenge() {
        let challenge = currentChallenge
        inputA = challenge.initialA
        inputB = challenge.initialB
        placedGate = nil
        isPowerOn = false
        isCorrect = false
        showSuccess = false
        showFeedbackMessage = false
        feedbackMessage = ""
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Ghost Hand
    // ══════════════════════════════════════════════════════════

    func startGhostHandTimer() {
        cancelGhostHand()
        showGhostHand = false
        ghostTimer = Timer.scheduledTimer(withTimeInterval: 4.0, repeats: false) { [weak self] _ in
            Task { @MainActor in
                guard let self = self, self.placedGate == nil else { return }
                withAnimation(.easeInOut(duration: 0.6)) { self.showGhostHand = true }
            }
        }
    }

    func cancelGhostHand() {
        ghostTimer?.invalidate(); ghostTimer = nil
        if showGhostHand {
            withAnimation(.easeOut(duration: 0.3)) { showGhostHand = false }
        }
    }

    func resetMission() {
        currentChallengeIndex = 0
        missionComplete = false
        showPrestigeHook = false
        showMasterNode = false
        loadChallenge()
        startGhostHandTimer()
    }
}
