import SwiftUI

// ═══════════════════════════════════════════════════════════════
// MARK: - LogicBoardView v5.0 — UI Polish + Close Button
// ═══════════════════════════════════════════════════════════════
//
// CHANGES FROM v4:
// ✅ Close (X) button in HUD to return to map
// ✅ Instruction card: white background (systemBackground), not gray glass
// ✅ Drop zone: whiter fill, clearer border
// ✅ Toolbox: whiter background
// ✅ All manual verify logic preserved

struct LogicBoardView: View {
    @ObservedObject var viewModel: LogicMissionViewModel
    let onShowFlashcards: () -> Void
    let onComplete: () -> Void
    var onCompleteWithBonus: (() -> Void)? = nil
    var onDismiss: (() -> Void)? = nil

    @State private var cableDashPhase: CGFloat = 0
    @State private var breathScale: CGFloat = 1.0
    @State private var ghostOffset: CGFloat = 0
    @State private var ghostOpacity: Double = 0
    @State private var isTargeted = false
    @State private var wasTargeted = false

    var body: some View {
        ZStack {
            CleanBackgroundView()

            VStack(spacing: 16) {
                boardHUD.padding(.top, 10)
                challengeInstruction
                Spacer()
                circuitArea.padding(.horizontal, 16)
                Spacer()

                verifySection
                    .padding(.bottom, 6)

                toolbox.padding(.bottom, 20)
            }

            if viewModel.showGhostHand { ghostHandOverlay }
            if viewModel.showPrestigeHook { prestigeHookOverlay }
            if viewModel.missionComplete { missionCompleteOverlay }
        }
        .onAppear {
            viewModel.loadChallenge()
            viewModel.startGhostHandTimer()
            startAnimations()
        }
        .fullScreenCover(isPresented: $viewModel.showMasterNode) {
            MasterNodeStoryView(
                onComplete: {
                    viewModel.completeMasterNode()
                    onCompleteWithBonus?()
                },
                onSkip: {
                    viewModel.completeMasterNode()
                    onComplete()
                }
            )
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - HUD (with close button)
    // ══════════════════════════════════════════════════════════

    private var boardHUD: some View {
        HStack(spacing: 10) {
            // Close button — return to map
            Button {
                HapticManager.shared.playTap()
                onDismiss?()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(AppTheme.Colors.textPrimary.opacity(0.5))
                    .frame(width: 38, height: 38)
                    .background(Color.white.opacity(0.85))
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.06), radius: 4, y: 2)
            }

            // Help button
            Button {
                HapticManager.shared.playTap()
                onShowFlashcards()
            } label: {
                Label("Help", systemImage: "questionmark.circle.fill")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.vibrantLilac)
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(Color.white.opacity(0.85))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(AppTheme.Colors.vibrantLilac.opacity(0.25), lineWidth: 1))
                    .shadow(color: Color.black.opacity(0.06), radius: 4, y: 2)
            }

            Spacer()

            // Challenge counter
            HStack(spacing: 6) {
                Image(systemName: "star.fill").foregroundStyle(.yellow).font(.system(size: 13))
                Text("\(viewModel.currentChallengeIndex + 1)/\(viewModel.totalChallenges)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textPrimary)
            }
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(Color.white.opacity(0.85))
            .clipShape(Capsule())
            .shadow(color: Color.black.opacity(0.06), radius: 4, y: 2)
        }
        .padding(.horizontal, 16)
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Instruction Card (White, clear)
    // ══════════════════════════════════════════════════════════

    private var challengeInstruction: some View {
        Text(viewModel.currentChallenge.instruction)
            .font(AppTheme.Fonts.headline)
            .foregroundStyle(AppTheme.Colors.textPrimary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24).padding(.vertical, 18)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous)
                    .fill(Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous)
                    .stroke(Color.white.opacity(0.7), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.06), radius: 10, y: 4)
            .padding(.horizontal, 20)
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Circuit Area
    // ══════════════════════════════════════════════════════════

    private var circuitArea: some View {
        HStack(spacing: 12) {
            VStack(spacing: 24) {
                circuitToggle(label: "A", isOn: $viewModel.inputA)
                if viewModel.currentChallenge.requiredGate != .NOT {
                    circuitToggle(label: "B", isOn: $viewModel.inputB)
                }
            }
            .frame(width: 70)

            cableSection(isActive: viewModel.placedGate != nil)
            dropZoneSlot
            cableSection(isActive: viewModel.isPowerOn)
            outputSection.frame(width: 75)
        }
        .frame(height: 180)
    }

    private func circuitToggle(label: String, isOn: Binding<Bool>) -> some View {
        VStack(spacing: 6) {
            Text(label)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.Colors.textPrimary.opacity(0.7))
            Toggle("", isOn: isOn)
                .labelsHidden().tint(AppTheme.Colors.vibrantCyan)
                .padding(8)
                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.white))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.white.opacity(0.6), lineWidth: 1))
                .shadow(color: Color.black.opacity(0.05), radius: 3, y: 2)
                .onChange(of: isOn.wrappedValue) { _, _ in
                    HapticManager.shared.selection()
                    viewModel.checkAnswer()
                }
        }
    }

    private func cableSection(isActive: Bool) -> some View {
        ZStack {
            Path { p in p.move(to: CGPoint(x: 0, y: 40)); p.addLine(to: CGPoint(x: 50, y: 40)) }
                .stroke(isActive ? AppTheme.Colors.vibrantCyan : Color.gray.opacity(0.2),
                        style: StrokeStyle(lineWidth: 5, lineCap: .round, dash: [10, 8], dashPhase: cableDashPhase))
                .shadow(color: isActive ? AppTheme.Colors.vibrantCyan.opacity(0.6) : .clear, radius: 6)
        }
        .frame(maxWidth: .infinity).frame(height: 80)
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Drop Zone (Whiter, clearer)
    // ══════════════════════════════════════════════════════════

    private var dropZoneSlot: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .strokeBorder(
                            isTargeted ? AppTheme.Colors.vibrantCyan : Color.gray.opacity(0.2),
                            style: StrokeStyle(lineWidth: isTargeted ? 3 : 2, dash: viewModel.placedGate == nil ? [8, 6] : [])
                        )
                )
                .shadow(color: isTargeted ? AppTheme.Colors.vibrantCyan.opacity(0.25) : Color.black.opacity(0.06), radius: isTargeted ? 12 : 6, y: 4)
                .scaleEffect(isTargeted ? 1.08 : (viewModel.placedGate == nil ? breathScale : 1.0))
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isTargeted)

            if let gate = viewModel.placedGate {
                VStack(spacing: 5) {
                    Image(systemName: gate.sfSymbol)
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(gate.color)
                        .shadow(color: gate.color.opacity(0.3), radius: 4)
                    Text(gate.label)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(gate.color)
                }
                .onTapGesture { viewModel.removeGate() }
            } else {
                VStack(spacing: 4) {
                    Image(systemName: "sparkles")
                        .font(.title2)
                        .foregroundStyle(isTargeted ? AppTheme.Colors.vibrantCyan : Color.gray.opacity(0.35))
                    if isTargeted {
                        Text("Drop here!")
                            .font(AppTheme.Fonts.micro)
                            .foregroundStyle(AppTheme.Colors.vibrantCyan)
                            .transition(.opacity.combined(with: .scale))
                    }
                }
                .animation(AppTheme.Animations.snappy, value: isTargeted)
            }
        }
        .frame(width: 105, height: 105)
        .dropDestination(for: String.self) { items, _ in
            guard let raw = items.first, let gate = LogicGate(rawValue: raw) else { return false }
            viewModel.placeGate(gate)
            HapticManager.shared.impact(.medium)
            return true
        } isTargeted: { targeted in
            if targeted && !wasTargeted { HapticManager.shared.selection() }
            wasTargeted = targeted
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { isTargeted = targeted }
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Output (isPowerOn)
    // ══════════════════════════════════════════════════════════

    private var outputSection: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(viewModel.isPowerOn ? AppTheme.Colors.vibrantCyan.opacity(0.15) : Color.white.opacity(0.6))
                    .overlay(Circle().stroke(viewModel.isPowerOn ? AppTheme.Colors.vibrantCyan.opacity(0.4) : Color.gray.opacity(0.15), lineWidth: 2))
                    .shadow(color: viewModel.isPowerOn ? AppTheme.Colors.vibrantCyan.opacity(0.3) : .clear, radius: 8)
                Image(systemName: viewModel.isPowerOn ? "lightbulb.fill" : "lightbulb")
                    .font(.system(size: 26))
                    .foregroundStyle(viewModel.isPowerOn ? .yellow : Color.gray.opacity(0.3))
                    .shadow(color: viewModel.isPowerOn ? .yellow.opacity(0.6) : .clear, radius: 8)
            }
            .frame(width: 65, height: 65)
            .animation(.spring(), value: viewModel.isPowerOn)

            Text(viewModel.isPowerOn ? "ON" : "OFF")
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(viewModel.isPowerOn ? AppTheme.Colors.vibrantCyan : Color.gray.opacity(0.4))
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Verify Section
    // ══════════════════════════════════════════════════════════

    private var verifySection: some View {
        VStack(spacing: 10) {
            if viewModel.showFeedbackMessage {
                Text(viewModel.feedbackMessage)
                    .font(AppTheme.Fonts.caption)
                    .foregroundStyle(AppTheme.Colors.vibrantPink)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }

            if viewModel.isCorrect {
                Button {
                    viewModel.advanceToNext()
                } label: {
                    HStack(spacing: 10) {
                        Text("Next Challenge")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                        Image(systemName: "arrow.right.circle.fill").font(.title3)
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity).padding(.vertical, 16)
                    .background(
                        Capsule().fill(
                            LinearGradient(
                                colors: [AppTheme.Colors.vibrantPink, AppTheme.Colors.vibrantLilac],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                    )
                    .shadow(color: AppTheme.Colors.vibrantPink.opacity(0.4), radius: 12, y: 6)
                }
                .padding(.horizontal, 36)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                Button {
                    viewModel.verifyCircuit()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "bolt.circle.fill").font(.title3)
                        Text("Verify Circuit")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity).padding(.vertical, 16)
                    .background(
                        Capsule().fill(
                            viewModel.placedGate != nil
                                ? AppTheme.Colors.vibrantCyan
                                : Color.gray.opacity(0.25)
                        )
                    )
                    .shadow(
                        color: viewModel.placedGate != nil
                            ? AppTheme.Colors.vibrantCyan.opacity(0.3) : .clear,
                        radius: 10, y: 5
                    )
                }
                .disabled(viewModel.placedGate == nil)
                .padding(.horizontal, 36)
            }
        }
        .animation(AppTheme.Animations.bouncy, value: viewModel.isCorrect)
        .animation(AppTheme.Animations.smooth, value: viewModel.showFeedbackMessage)
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Toolbox (Whiter)
    // ══════════════════════════════════════════════════════════

    private var toolbox: some View {
        HStack(spacing: 16) {
            ForEach(LogicGate.allCases) { gate in
                VStack(spacing: 6) {
                    Image(systemName: gate.sfSymbol)
                        .font(.system(size: 28, weight: .bold)).foregroundStyle(gate.color)
                    Text(gate.label)
                        .font(.system(size: 11, weight: .bold, design: .rounded)).foregroundStyle(gate.color)
                }
                .frame(width: 85, height: 85)
                .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Color.white))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(gate.color.opacity(0.25), lineWidth: 1.5))
                .shadow(color: gate.color.opacity(0.12), radius: 6, y: 3)
                .draggable(gate.rawValue) {
                    VStack(spacing: 4) {
                        Image(systemName: gate.sfSymbol).font(.system(size: 30, weight: .bold)).foregroundStyle(gate.color)
                        Text(gate.label).font(.system(size: 10, weight: .bold, design: .rounded)).foregroundStyle(gate.color)
                    }
                    .frame(width: 76, height: 76)
                    .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Color.white.opacity(0.95)).shadow(color: gate.color.opacity(0.3), radius: 8))
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color(white: 0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(Color.white.opacity(0.6), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.06), radius: 10, y: 5)
        .padding(.horizontal, 20)
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Overlays
    // ══════════════════════════════════════════════════════════

    private var prestigeHookOverlay: some View {
        ZStack {
            Color.black.opacity(0.4).ignoresSafeArea().onTapGesture { }
            VStack(spacing: 22) {
                ZStack {
                    Circle().fill(AppTheme.Colors.vibrantCyan.opacity(0.1)).frame(width: 90, height: 90).blur(radius: 12)
                    Image(systemName: "cpu.fill").font(.system(size: 42))
                        .foregroundStyle(LinearGradient(colors: [AppTheme.Colors.vibrantCyan, AppTheme.Colors.vibrantLilac], startPoint: .topLeading, endPoint: .bottomTrailing))
                }
                Text("Prestige Challenge:\nThe Blackout Paradox")
                    .font(AppTheme.Fonts.headerSmall).foregroundStyle(AppTheme.Colors.textPrimary).multilineTextAlignment(.center)
                Text("You restored the basics! The core is still locked. Ready for an advanced challenge to earn **+500 XP** and the **Lead Engineer** badge?")
                    .font(AppTheme.Fonts.body).foregroundStyle(AppTheme.Colors.textSecondary).multilineTextAlignment(.center).lineSpacing(3)
                PrimaryButton(title: "Accept the Challenge!", icon: "bolt.fill", color: AppTheme.Colors.vibrantCyan) {
                    HapticManager.shared.playSuccess(); viewModel.acceptPrestigeChallenge()
                }
                Button { HapticManager.shared.playTap(); viewModel.declinePrestigeChallenge() } label: {
                    Text("Continue without challenge").font(AppTheme.Fonts.caption).foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.6))
                }
            }
            .padding(26)
            .background(RoundedRectangle(cornerRadius: 30, style: .continuous).fill(Color.white))
            .overlay(RoundedRectangle(cornerRadius: 30, style: .continuous).stroke(Color.white.opacity(0.6), lineWidth: 1))
            .shadow(color: Color.black.opacity(0.1), radius: 20, y: 10).padding(.horizontal, 24)
        }
        .transition(.opacity.combined(with: .scale(scale: 0.92)))
    }

    private var missionCompleteOverlay: some View {
        ZStack {
            Color.black.opacity(0.4).ignoresSafeArea()
            VStack(spacing: 22) {
                Image(systemName: "checkmark.seal.fill").font(.system(size: 56)).foregroundStyle(AppTheme.Colors.vibrantMint).shadow(color: AppTheme.Colors.vibrantMint.opacity(0.4), radius: 14)
                Text("Mission Complete!").font(AppTheme.Fonts.headerSmall).foregroundStyle(AppTheme.Colors.textPrimary)
                Text("You've learned how AND, OR, and NOT gates control signals — just like a real engineer!").font(AppTheme.Fonts.body).foregroundStyle(AppTheme.Colors.textSecondary).multilineTextAlignment(.center).lineSpacing(3)
                PrimaryButton(title: "Back to Map", icon: "map.fill", color: AppTheme.Colors.vibrantMint) { HapticManager.shared.playSuccess(); onComplete() }
            }
            .padding(26)
            .background(RoundedRectangle(cornerRadius: 30, style: .continuous).fill(Color.white))
            .overlay(RoundedRectangle(cornerRadius: 30, style: .continuous).stroke(Color.white.opacity(0.6), lineWidth: 1))
            .shadow(color: Color.black.opacity(0.1), radius: 20, y: 10).padding(.horizontal, 24)
        }
        .transition(.opacity)
    }

    private var ghostHandOverlay: some View {
        Image(systemName: "hand.tap.fill").font(.system(size: 40))
            .foregroundStyle(AppTheme.Colors.vibrantLilac.opacity(0.3))
            .offset(y: ghostOffset).opacity(ghostOpacity).allowsHitTesting(false)
            .onAppear {
                ghostOffset = 60; ghostOpacity = 0
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: false)) { ghostOffset = -50 }
                withAnimation(.easeIn(duration: 0.5).repeatForever(autoreverses: true)) { ghostOpacity = 0.5 }
            }
    }

    private func startAnimations() {
        withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) { cableDashPhase = 36 }
        withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) { breathScale = 1.04 }
    }
}
