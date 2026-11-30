import SwiftUI

// ═══════════════════════════════════════════════════════════════
// MARK: - MasterNodeStoryView v3.0 — Visual Overhaul
// ═══════════════════════════════════════════════════════════════
//
// SAME LOGIC: Two-phase puzzle, (A && B) || C, binary win tiers.
// NEW VISUALS: Apple Design Award quality. Scannable, playful,
// big type, icon-driven, zero "textbook" energy.
//
// Phase 1: C locked. Must solve A AND B.
// Phase 2: C unlocked. Override = amber win, A+B = green win.

struct MasterNodeStoryView: View {
    let onComplete: () -> Void
    let onSkip: () -> Void

    // ── Inputs ──
    @State private var powerOn = false
    @State private var coolantOn = false
    @State private var overrideOn = false

    // ── Game Phases ──
    @State private var currentPhase: GamePhase = .primary
    @State private var overrideUnlocked = false

    // ── UI State ──
    @State private var cableDashPhase: CGFloat = 0
    @State private var showWinCard = false
    @State private var winTier: WinTier = .green
    @State private var hasTriggeredWin = false
    @State private var feedbackMessage: String? = nil
    @State private var feedbackIcon: String = "exclamationmark.triangle.fill"
    @State private var feedbackColor: Color = .pink
    @State private var feedbackIsSuccess = false
    @State private var attemptCount = 0
    @State private var phase1Attempts = 0
    @State private var showSchematic = false
    @State private var headerAppeared = false
    @State private var showPhaseTransition = false

    @Environment(\.dismiss) var dismiss

    // ── Logic ──
    private var andOutput: Bool { powerOn && coolantOn }
    private var finalOutput: Bool { andOutput || (overrideUnlocked && overrideOn) }

    // Alert magenta (replaces orange — harmonizes with pastel palette)
    private let alertMagenta = Color(red: 0.85, green: 0.15, blue: 0.55)

    enum GamePhase { case primary, full }
    enum WinTier { case green, amber }

    var body: some View {
        ZStack {
            CleanBackgroundView()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 28) {
                    header
                    phaseIndicator
                    missionBriefing
                    schematicDiagram
                    controlPanel

                    if let _ = feedbackMessage { feedbackCard }

                    executeButton
                    skipButton

                    Spacer(minLength: 50)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
            }

            if showPhaseTransition { phaseTransitionOverlay }
            if showWinCard { winCelebration }
        }
        .onAppear {
            withAnimation(AppTheme.Animations.bouncy.delay(0.2)) { headerAppeared = true }
            withAnimation(AppTheme.Animations.smooth.delay(0.4)) { showSchematic = true }
            withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) { cableDashPhase = 36 }
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Header (Clean, Minimal)
    // ══════════════════════════════════════════════════════════

    private var header: some View {
        HStack {
            Button {
                HapticManager.shared.playTap(); dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                    .frame(width: 38, height: 38)
                    .background(Color.white.opacity(0.9))
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.06), radius: 4, y: 2)
            }

            Spacer()

            // Alert pill
            HStack(spacing: 5) {
                Circle().fill(AppTheme.Colors.vibrantPink).frame(width: 8, height: 8)
                Text("CRITICAL")
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .tracking(2)
                    .foregroundStyle(AppTheme.Colors.vibrantPink)
            }
            .padding(.horizontal, 14).padding(.vertical, 7)
            .background(AppTheme.Colors.vibrantPink.opacity(0.1))
            .clipShape(Capsule())

            Spacer()

            Text("👩‍💻").font(.system(size: 30))
        }
        .opacity(headerAppeared ? 1 : 0)
        .offset(y: headerAppeared ? 0 : -10)
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Phase Indicator
    // ══════════════════════════════════════════════════════════

    private var phaseIndicator: some View {
        HStack(spacing: 0) {
            phaseChip(num: 1, label: "Primary", done: currentPhase == .full, active: true)
            Rectangle().fill(currentPhase == .full ? AppTheme.Colors.vibrantMint : Color.gray.opacity(0.15))
                .frame(height: 2).frame(maxWidth: 30)
            phaseChip(num: 2, label: "Full Access", done: false, active: currentPhase == .full)
        }
    }

    private func phaseChip(num: Int, label: String, done: Bool, active: Bool) -> some View {
        HStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(done ? AppTheme.Colors.vibrantMint : (active ? AppTheme.Colors.vibrantCyan : Color.gray.opacity(0.12)))
                    .frame(width: 26, height: 26)
                if done {
                    Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(.white)
                } else {
                    Text("\(num)").font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(active ? .white : Color.gray.opacity(0.4))
                }
            }
            Text(label)
                .font(.system(size: 13, weight: active ? .bold : .medium, design: .rounded))
                .foregroundStyle(active ? AppTheme.Colors.textPrimary : AppTheme.Colors.textSecondary.opacity(0.5))
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(Color.white.opacity(active ? 0.85 : 0.4))
        .clipShape(Capsule())
        .shadow(color: Color.black.opacity(active ? 0.05 : 0), radius: 3, y: 2)
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Mission Briefing (Scannable, not a textbook)
    // ══════════════════════════════════════════════════════════

    private var missionBriefing: some View {
        VStack(spacing: 0) {
            if currentPhase == .primary {
                phase1Briefing
            } else {
                phase2Briefing
            }
        }
    }

    private var phase1Briefing: some View {
        VStack(spacing: 20) {
            // Big emotional hook
            VStack(spacing: 8) {
                Text("Core Overheating!")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textPrimary)

                Text("Activate both systems to cool it down")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textSecondary)
            }

            // Visual equation — icons, not words
            HStack(spacing: 14) {
                iconPill(icon: "bolt.fill", label: "POWER", color: AppTheme.Colors.vibrantCyan)
                Text("+")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.4))
                iconPill(icon: "snowflake", label: "COOLANT", color: AppTheme.Colors.vibrantLilac)
                Text("=")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.4))
                iconPill(icon: "checkmark.shield.fill", label: "SAFE", color: AppTheme.Colors.vibrantMint)
            }

            // Locked hint
            HStack(spacing: 8) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.gray.opacity(0.4))
                Text("Override locked until you prove AND logic")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.6))
            }
            .padding(.top, 4)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.white.opacity(0.75))
                .background(RoundedRectangle(cornerRadius: 28, style: .continuous).fill(.ultraThinMaterial))
        )
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(Color.white.opacity(0.6), lineWidth: 1))
        .shadow(color: AppTheme.Colors.glassShadow, radius: 14, y: 6)
    }

    private var phase2Briefing: some View {
        VStack(spacing: 20) {
            VStack(spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "lock.open.fill")
                        .foregroundStyle(AppTheme.Colors.vibrantMint)
                    Text("Full Authority!")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.Colors.textPrimary)
                }

                Text("Choose your path wisely")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textSecondary)
            }

            // Two paths side by side
            HStack(spacing: 12) {
                pathCard(
                    icon: "bolt.fill", icon2: "snowflake",
                    title: "Primary",
                    subtitle: "A + B",
                    badge: "STABLE",
                    badgeColor: AppTheme.Colors.vibrantMint
                )
                pathCard(
                    icon: "exclamationmark.shield.fill", icon2: nil,
                    title: "Override",
                    subtitle: "Switch C",
                    badge: "RISKY",
                    badgeColor: alertMagenta
                )
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.white.opacity(0.75))
                .background(RoundedRectangle(cornerRadius: 28, style: .continuous).fill(.ultraThinMaterial))
        )
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(Color.white.opacity(0.6), lineWidth: 1))
        .shadow(color: AppTheme.Colors.glassShadow, radius: 14, y: 6)
    }

    private func iconPill(icon: String, label: String, color: Color) -> some View {
        VStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(color)
                .frame(width: 48, height: 48)
                .background(color.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            Text(label)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(color)
        }
    }

    private func pathCard(icon: String, icon2: String?, title: String, subtitle: String, badge: String, badgeColor: Color) -> some View {
        VStack(spacing: 10) {
            HStack(spacing: 4) {
                Image(systemName: icon).font(.system(size: 18, weight: .bold)).foregroundStyle(badgeColor)
                if let i2 = icon2 {
                    Text("+").font(.system(size: 12, weight: .bold)).foregroundStyle(Color.gray.opacity(0.3))
                    Image(systemName: i2).font(.system(size: 18, weight: .bold)).foregroundStyle(badgeColor)
                }
            }
            .frame(width: 56, height: 40)

            Text(title).font(.system(size: 15, weight: .bold, design: .rounded)).foregroundStyle(AppTheme.Colors.textPrimary)
            Text(subtitle).font(.system(size: 12, weight: .medium, design: .rounded)).foregroundStyle(AppTheme.Colors.textSecondary)

            Text(badge)
                .font(.system(size: 9, weight: .black, design: .rounded))
                .tracking(1)
                .foregroundStyle(badgeColor)
                .padding(.horizontal, 8).padding(.vertical, 3)
                .background(badgeColor.opacity(0.1))
                .clipShape(Capsule())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.6))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(badgeColor.opacity(0.15), lineWidth: 1))
        )
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Schematic Diagram (bigger, cleaner)
    // ══════════════════════════════════════════════════════════

    private var schematicDiagram: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "cpu").font(.system(size: 12, weight: .bold)).foregroundStyle(AppTheme.Colors.vibrantCyan)
                Text("CIRCUIT SCHEMATIC")
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .tracking(1.5).foregroundStyle(AppTheme.Colors.vibrantCyan)
                Spacer()
            }

            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white.opacity(0.65))
                    .frame(height: 220)

                Canvas { context, size in
                    let midY = size.height / 2
                    let gateX = size.width * 0.48
                    let orX = size.width * 0.70

                    drawCable(context: context, from: CGPoint(x: 70, y: midY - 35), to: CGPoint(x: gateX - 22, y: midY - 15), active: powerOn, phase: cableDashPhase)
                    drawCable(context: context, from: CGPoint(x: 70, y: midY + 35), to: CGPoint(x: gateX - 22, y: midY + 15), active: coolantOn, phase: cableDashPhase)
                    drawCable(context: context, from: CGPoint(x: gateX + 22, y: midY), to: CGPoint(x: orX - 22, y: midY - 12), active: andOutput, phase: cableDashPhase)

                    let cActive = overrideUnlocked && overrideOn
                    let cCol = cActive ? alertMagenta.opacity(0.8) : (overrideUnlocked ? Color.gray.opacity(0.15) : Color.gray.opacity(0.06))
                    drawCable(context: context, from: CGPoint(x: 70, y: midY + 85), to: CGPoint(x: orX - 22, y: midY + 12), active: cActive, phase: cableDashPhase, color: cCol)

                    drawCable(context: context, from: CGPoint(x: orX + 22, y: midY), to: CGPoint(x: size.width - 35, y: midY), active: finalOutput, phase: cableDashPhase)
                }
                .frame(height: 220)

                // Labels overlay
                HStack {
                    VStack(alignment: .leading, spacing: 18) {
                        signalDot("A", sub: "POWER", color: AppTheme.Colors.vibrantCyan, active: powerOn)
                        signalDot("B", sub: "COOLANT", color: AppTheme.Colors.vibrantLilac, active: coolantOn)
                        signalDot("C", sub: "OVERRIDE",
                                  color: overrideUnlocked ? alertMagenta : Color.gray.opacity(0.25),
                                  active: overrideUnlocked && overrideOn,
                                  locked: !overrideUnlocked)
                    }
                    .frame(width: 85)

                    Spacer()

                    gateChip("AND", icon: "arrow.triangle.merge", color: AppTheme.Colors.vibrantCyan, active: andOutput)
                        .offset(x: -8)

                    Spacer()

                    gateChip("OR", icon: "arrow.triangle.branch",
                             color: overrideUnlocked ? AppTheme.Colors.vibrantLilac : Color.gray.opacity(0.25),
                             active: finalOutput)
                    .opacity(overrideUnlocked ? 1.0 : 0.35)

                    Spacer()

                    // Output
                    VStack(spacing: 5) {
                        Image(systemName: finalOutput ? "antenna.radiowaves.left.and.right" : "antenna.radiowaves.left.and.right.slash")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(finalOutput ? (andOutput ? AppTheme.Colors.vibrantMint : alertMagenta) : Color.gray.opacity(0.25))
                            .shadow(color: finalOutput ? (andOutput ? AppTheme.Colors.vibrantMint.opacity(0.5) : alertMagenta.opacity(0.4)) : .clear, radius: 6)
                        Text(finalOutput ? (andOutput ? "STABLE" : "RISKY") : "OFF")
                            .font(.system(size: 9, weight: .black, design: .rounded))
                            .foregroundStyle(finalOutput ? (andOutput ? AppTheme.Colors.vibrantMint : alertMagenta) : Color.gray.opacity(0.3))
                    }
                    .frame(width: 58)
                }
                .padding(.horizontal, 10)
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color.white.opacity(0.7))
                .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(.ultraThinMaterial))
        )
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(Color.white.opacity(0.55), lineWidth: 1))
        .shadow(color: AppTheme.Colors.glassShadow, radius: 12, y: 5)
        .opacity(showSchematic ? 1 : 0)
        .offset(y: showSchematic ? 0 : 12)
    }

    private func signalDot(_ letter: String, sub: String, color: Color, active: Bool, locked: Bool = false) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(active ? color : (locked ? Color.gray.opacity(0.1) : Color.gray.opacity(0.15)))
                .frame(width: 10, height: 10)
                .shadow(color: active ? color.opacity(0.5) : .clear, radius: 3)
                .overlay(
                    Group {
                        if locked { Image(systemName: "lock.fill").font(.system(size: 6)).foregroundStyle(Color.gray.opacity(0.4)) }
                    }
                )
            VStack(alignment: .leading, spacing: 0) {
                Text(letter).font(.system(size: 13, weight: .black, design: .rounded)).foregroundStyle(color)
                Text(sub).font(.system(size: 8, weight: .bold, design: .rounded)).foregroundStyle(color.opacity(0.6))
            }
        }
    }

    private func gateChip(_ label: String, icon: String, color: Color, active: Bool) -> some View {
        VStack(spacing: 3) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(active ? color : color.opacity(0.35))
            Text(label)
                .font(.system(size: 11, weight: .black, design: .rounded))
                .foregroundStyle(active ? color : color.opacity(0.35))
        }
        .frame(width: 52, height: 52)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(active ? color.opacity(0.1) : Color.white.opacity(0.4)))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(active ? color.opacity(0.4) : Color.gray.opacity(0.1), lineWidth: 1.5))
        .shadow(color: active ? color.opacity(0.15) : .clear, radius: 4)
    }

    private func drawCable(context: GraphicsContext, from: CGPoint, to: CGPoint, active: Bool, phase: CGFloat, color: Color? = nil) {
        var path = Path()
        path.move(to: from)
        let midX = (from.x + to.x) / 2
        path.addCurve(to: to, control1: CGPoint(x: midX, y: from.y), control2: CGPoint(x: midX, y: to.y))
        let c = color ?? (active ? AppTheme.Colors.vibrantCyan.opacity(0.8) : Color.gray.opacity(0.1))
        context.stroke(path, with: .color(c), style: StrokeStyle(lineWidth: active ? 3 : 2, lineCap: .round, dash: [8, 6], dashPhase: phase))
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Control Panel (big, tactile)
    // ══════════════════════════════════════════════════════════

    private var controlPanel: some View {
        VStack(spacing: 16) {
            HStack(spacing: 6) {
                Image(systemName: "slider.horizontal.3").font(.system(size: 12, weight: .bold)).foregroundStyle(AppTheme.Colors.vibrantCyan)
                Text("CONTROLS")
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .tracking(1.5).foregroundStyle(AppTheme.Colors.vibrantCyan)
                Spacer()
            }

            bigSwitch(label: "POWER", letter: "A", icon: "bolt.fill", color: AppTheme.Colors.vibrantCyan, isOn: $powerOn, locked: false)
            bigSwitch(label: "COOLANT", letter: "B", icon: "snowflake", color: AppTheme.Colors.vibrantLilac, isOn: $coolantOn, locked: false)

            // Override — locked in phase 1
            ZStack {
                bigSwitch(label: "OVERRIDE", letter: "C", icon: "exclamationmark.shield.fill", color: overrideUnlocked ? alertMagenta : Color.gray, isOn: $overrideOn, locked: !overrideUnlocked)
                    .opacity(overrideUnlocked ? 1.0 : 0.45)
                    .disabled(!overrideUnlocked)

                if !overrideUnlocked {
                    HStack(spacing: 5) {
                        Image(systemName: "lock.fill").font(.system(size: 11))
                        Text("Complete Phase 1")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(Color.gray.opacity(0.55))
                    .padding(.horizontal, 14).padding(.vertical, 7)
                    .background(Color.white.opacity(0.92)).clipShape(Capsule())
                    .shadow(color: Color.black.opacity(0.04), radius: 3)
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color.white.opacity(0.75))
                .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(.ultraThinMaterial))
        )
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(Color.white.opacity(0.55), lineWidth: 1))
        .shadow(color: AppTheme.Colors.glassShadow, radius: 12, y: 5)
    }

    private func bigSwitch(label: String, letter: String, icon: String, color: Color, isOn: Binding<Bool>, locked: Bool) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(isOn.wrappedValue && !locked ? color : Color.gray.opacity(0.35))
                .frame(width: 42, height: 42)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(isOn.wrappedValue && !locked ? color.opacity(0.12) : Color.gray.opacity(0.04))
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(locked ? Color.gray.opacity(0.35) : AppTheme.Colors.textPrimary)
                Text("Switch \(letter)")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textSecondary)
            }

            Spacer()

            Toggle("", isOn: isOn).labelsHidden().tint(color).disabled(locked)
                .scaleEffect(1.05)
                .onChange(of: isOn.wrappedValue) { _, _ in
                    if !locked { HapticManager.shared.selection(); feedbackMessage = nil }
                }
        }
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isOn.wrappedValue && !locked ? color.opacity(0.04) : Color.clear)
        )
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Feedback Card
    // ══════════════════════════════════════════════════════════

    @ViewBuilder
    private var feedbackCard: some View {
        if let msg = feedbackMessage {
            HStack(spacing: 12) {
                Image(systemName: feedbackIcon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(feedbackColor)
                Text(msg)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .lineSpacing(3)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(feedbackColor.opacity(0.06))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(feedbackColor.opacity(0.2), lineWidth: 1))
            )
            .transition(.opacity.combined(with: .scale(scale: 0.96)))
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Execute & Skip
    // ══════════════════════════════════════════════════════════

    private var executeButton: some View {
        let btnColor: Color = {
            if currentPhase == .primary { return andOutput ? AppTheme.Colors.vibrantMint : AppTheme.Colors.vibrantCyan }
            return finalOutput ? (andOutput ? AppTheme.Colors.vibrantMint : alertMagenta) : AppTheme.Colors.vibrantPink
        }()

        return PrimaryButton(
            title: currentPhase == .primary ? "ENGAGE PRIMARY" : "EXECUTE PROTOCOL",
            icon: "bolt.circle.fill",
            color: btnColor
        ) { executeProtocol() }
    }

    private var skipButton: some View {
        Button { HapticManager.shared.playTap(); onSkip() } label: {
            Text("Skip challenge")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.4))
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Game Logic (Unchanged)
    // ══════════════════════════════════════════════════════════

    private func executeProtocol() {
        attemptCount += 1
        if currentPhase == .primary { phase1Attempts += 1; executePrimary() }
        else { executeFull() }
    }

    private func executePrimary() {
        withAnimation(AppTheme.Animations.snappy) {
            if andOutput {
                feedbackIsSuccess = true
                feedbackIcon = "checkmark.circle.fill"
                feedbackColor = AppTheme.Colors.vibrantMint
                feedbackMessage = "Both systems active! You understand AND logic!"
                HapticManager.shared.playSuccess()
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                    withAnimation(AppTheme.Animations.bouncy) { showPhaseTransition = true }
                }
            } else {
                feedbackIsSuccess = false
                feedbackColor = alertMagenta
                HapticManager.shared.notification(.warning)
                if !powerOn && !coolantOn {
                    feedbackIcon = "bolt.slash.fill"
                    feedbackMessage = "Everything is OFF! Turn on Power and Coolant."
                } else if powerOn && !coolantOn {
                    feedbackIcon = "flame.fill"
                    feedbackMessage = "Power ON but no cooling! AND needs BOTH."
                } else {
                    feedbackIcon = "snowflake"
                    feedbackMessage = "Coolant running but no power. AND needs BOTH."
                }
            }
        }
    }

    private func executeFull() {
        withAnimation(AppTheme.Animations.snappy) {
            if finalOutput {
                feedbackIsSuccess = true
                if andOutput {
                    winTier = .green
                    feedbackIcon = "checkmark.shield.fill"
                    feedbackColor = AppTheme.Colors.vibrantMint
                    feedbackMessage = "STABILITY RESTORED! The safest, smartest path."
                } else {
                    winTier = .amber
                    feedbackIcon = "exclamationmark.shield.fill"
                    feedbackColor = alertMagenta
                    feedbackMessage = "Override engaged! It works... but it's risky."
                }
                if !hasTriggeredWin {
                    hasTriggeredWin = true; HapticManager.shared.playLevelUp()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                        withAnimation(AppTheme.Animations.bouncy) { showWinCard = true }
                    }
                }
            } else {
                feedbackIsSuccess = false; feedbackColor = alertMagenta
                HapticManager.shared.notification(.warning)
                if !powerOn && !coolantOn && !overrideOn {
                    feedbackIcon = "bolt.slash.fill"; feedbackMessage = "All switches OFF. Pick a path!"
                } else if powerOn && !coolantOn && !overrideOn {
                    feedbackIcon = "flame.fill"; feedbackMessage = "Power alone isn't enough. Add Coolant or try Override."
                } else if !powerOn && coolantOn && !overrideOn {
                    feedbackIcon = "snowflake"; feedbackMessage = "Coolant alone won't work. Add Power or try Override."
                } else {
                    feedbackIcon = "questionmark.circle.fill"; feedbackMessage = "Check your switches and try again!"
                }
            }
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Phase Transition
    // ══════════════════════════════════════════════════════════

    private var phaseTransitionOverlay: some View {
        ZStack {
            Color.black.opacity(0.35).ignoresSafeArea()

            VStack(spacing: 24) {
                Image(systemName: "lock.open.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(AppTheme.Colors.vibrantMint)
                    .shadow(color: AppTheme.Colors.vibrantMint.opacity(0.4), radius: 10)

                Text("Phase 1 Complete!")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textPrimary)

                Text("Override is now unlocked.\nBut the primary path gives a perfect score!")
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center).lineSpacing(3)

                PrimaryButton(title: "Unlock Full Access", icon: "lock.open.fill", color: AppTheme.Colors.vibrantCyan) {
                    HapticManager.shared.playUnlock()
                    withAnimation(AppTheme.Animations.bouncy) {
                        showPhaseTransition = false; currentPhase = .full; overrideUnlocked = true
                        powerOn = false; coolantOn = false; overrideOn = false; feedbackMessage = nil
                    }
                }
            }
            .padding(30)
            .background(
                RoundedRectangle(cornerRadius: 32, style: .continuous)
                    .fill(Color.white.opacity(0.94))
                    .background(RoundedRectangle(cornerRadius: 32, style: .continuous).fill(.ultraThinMaterial))
            )
            .overlay(RoundedRectangle(cornerRadius: 32, style: .continuous).stroke(Color.white.opacity(0.6), lineWidth: 1))
            .shadow(color: AppTheme.Colors.glassShadow, radius: 24, y: 10)
            .padding(.horizontal, 24)
        }
        .transition(.scale.combined(with: .opacity))
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Win Celebration (Tiered)
    // ══════════════════════════════════════════════════════════

    private var winCelebration: some View {
        let isGreen = winTier == .green
        let mainColor = isGreen ? AppTheme.Colors.vibrantMint : alertMagenta

        return ZStack {
            Color.black.opacity(0.4).ignoresSafeArea()

            VStack(spacing: 20) {
                // Badge
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            colors: isGreen
                                ? [AppTheme.Colors.vibrantMint, AppTheme.Colors.vibrantCyan]
                                : [alertMagenta, AppTheme.Colors.vibrantPink],
                            startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 96, height: 96)
                        .shadow(color: mainColor.opacity(0.5), radius: 18)
                    Image(systemName: isGreen ? "star.circle.fill" : "exclamationmark.shield.fill")
                        .font(.system(size: 44)).foregroundStyle(.white)
                }

                Text(isGreen ? "LEAD ENGINEER" : "EMERGENCY RESPONDER")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .tracking(2.5).foregroundStyle(mainColor)

                Text(isGreen ? "Station fully stabilized!" : "Station online — unstable")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textPrimary)

                if isGreen {
                    Text("You chose the safest path. True engineering mastery!")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                } else {
                    VStack(spacing: 10) {
                        Text("Override saved the day, but it's risky long-term.")
                            .font(.system(size: 15, weight: .medium, design: .rounded))
                            .foregroundStyle(AppTheme.Colors.textSecondary)
                            .multilineTextAlignment(.center)
                        HStack(spacing: 5) {
                            Image(systemName: "lightbulb.fill").font(.system(size: 13)).foregroundStyle(.yellow)
                            Text("Try A+B for a perfect score!")
                                .font(.system(size: 14, weight: .bold, design: .rounded))
                                .foregroundStyle(AppTheme.Colors.vibrantCyan)
                        }
                    }
                }

                // Stats
                HStack(spacing: 14) {
                    winStat(icon: "bolt.fill", val: isGreen ? "+500" : "+250", label: "XP", color: AppTheme.Colors.vibrantCyan)
                    winStat(icon: isGreen ? "star.fill" : "shield.fill", val: isGreen ? "GOLD" : "BRONZE", label: "Badge", color: isGreen ? .yellow : alertMagenta)
                    winStat(icon: "brain.head.profile", val: "\(attemptCount)", label: attemptCount == 1 ? "Try" : "Tries", color: AppTheme.Colors.vibrantLilac)
                }

                // Status dot
                HStack(spacing: 6) {
                    Circle().fill(mainColor).frame(width: 8, height: 8)
                    Text(isGreen ? "All systems nominal" : "Emergency mode")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(mainColor)
                }
                .padding(.horizontal, 14).padding(.vertical, 6)
                .background(mainColor.opacity(0.08)).clipShape(Capsule())

                if attemptCount == 1 && isGreen {
                    Text("First try — incredible!")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.Colors.vibrantPink).italic()
                }

                PrimaryButton(title: "Complete Mission!", icon: "trophy.fill", color: mainColor) {
                    HapticManager.shared.playLevelUp(); onComplete()
                }
            }
            .padding(28)
            .background(
                RoundedRectangle(cornerRadius: 32, style: .continuous)
                    .fill(Color.white.opacity(0.94))
                    .background(RoundedRectangle(cornerRadius: 32, style: .continuous).fill(.ultraThinMaterial))
            )
            .overlay(RoundedRectangle(cornerRadius: 32, style: .continuous).stroke(Color.white.opacity(0.6), lineWidth: 1))
            .shadow(color: mainColor.opacity(0.25), radius: 28)
            .padding(.horizontal, 22)
        }
        .transition(.scale.combined(with: .opacity))
    }

    private func winStat(icon: String, val: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 16)).foregroundStyle(color)
            Text(val).font(.system(size: 16, weight: .bold, design: .rounded)).foregroundStyle(AppTheme.Colors.textPrimary)
            Text(label).font(.system(size: 10, weight: .semibold, design: .rounded)).foregroundStyle(AppTheme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 10)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(color.opacity(0.06)))
    }
}
