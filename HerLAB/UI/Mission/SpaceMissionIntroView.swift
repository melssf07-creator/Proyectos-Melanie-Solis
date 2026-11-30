import SwiftUI

// ═══════════════════════════════════════════════════════════════
// MARK: - SpaceMissionIntroView v4.0 — Kids Narrative Scroll
// ═══════════════════════════════════════════════════════════════
//
// Design principles (matching AdeleMissionIntroView):
// • Single continuous scroll — no splash gate
// • Big type, short punchy lines, no walls of text
// • Blocks: icon → big headline → one-liner. Repeat.
// • Accent = vibrantPink. Buttons match app palette.
// • Fun facts that actually surprise a 7-year-old
// ═══════════════════════════════════════════════════════════════

struct SpaceMissionIntroView: View {
    let onComplete: () -> Void

    @State private var scrollOffset: CGFloat = 0
    @State private var showSkyCapture = false
    @State private var adaFloat: CGFloat = 0
    @State private var greetingAppeared = false

    @Environment(\.dismiss) var dismiss

    private let accent = AppTheme.Colors.vibrantPink
    private let scrollRef: CGFloat = 900

    private var scrollProgress: CGFloat {
        min(max(-scrollOffset / scrollRef, 0), 1)
    }

    var body: some View {
        ZStack {
            CleanBackgroundView()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 0) {
                    GeometryReader { geo in
                        Color.clear.preference(
                            key: SpaceScrollKey.self,
                            value: geo.frame(in: .named("spaceScroll")).minY
                        )
                    }
                    .frame(height: 0)

                    VStack(spacing: 64) {
                        Color.clear.frame(height: 60)

                        titleSection
                        adaHeroCard
                        signalBlock
                        wowFactBlock
                        adaQuoteBlock
                        codeBlock
                        ctaSection

                        Color.clear.frame(height: 60)
                    }
                }
            }
            .coordinateSpace(name: "spaceScroll")
            .onPreferenceChange(SpaceScrollKey.self) { scrollOffset = $0 }
            .overlay(alignment: .top) { missionHUD }
        }
        .sheet(isPresented: $showSkyCapture) {
            SkyCaptureView(onComplete: onComplete)
        }
        .onAppear {
            HapticManager.shared.impact(.medium)
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                adaFloat = -5
            }
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Title
    // ══════════════════════════════════════════════════════════

    private var titleSection: some View {
        VStack(spacing: 16) {
            VStack(spacing: 10) {
                Text("MISSION 01")
                    .font(AppTheme.Fonts.caption).fontWeight(.bold)
                    .tracking(6)
                    .foregroundStyle(accent)

                Text("The Message\nfrom the Stars")
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)
            }

            ScrollHintView()
                .padding(.top, 8)
        }
        .padding(.horizontal, AppTheme.Layout.padding)
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Ada Hero Card
    // ══════════════════════════════════════════════════════════

    private var adaHeroCard: some View {
        HStack(spacing: 14) {
            Image("ada_mascot_pastel")
                .resizable()
                .scaledToFit()
                .frame(height: 110)
                .shadow(color: .black.opacity(0.1), radius: 6, y: 4)
                .offset(y: adaFloat)

            VStack(alignment: .leading, spacing: 6) {
                Text("Ada Lovelace")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textPrimary)

                Text("The world's first programmer")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(accent)

                Text("She coded before computers\neven existed!")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                    .lineSpacing(2)
            }

            Spacer(minLength: 0)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous)
                .fill(Color.white.opacity(0.75))
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous)
                        .fill(.ultraThinMaterial)
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous)
                .stroke(Color.white.opacity(0.55), lineWidth: 1)
        )
        .shadow(color: accent.opacity(0.1), radius: 12, y: 5)
        .padding(.horizontal, AppTheme.Layout.padding)
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Signal Block
    // ══════════════════════════════════════════════════════════

    private var signalBlock: some View {
        VStack(spacing: 20) {
            FloatingIconBubble(icon: "antenna.radiowaves.left.and.right", color: AppTheme.Colors.vibrantCyan)

            VStack(spacing: 6) {
                Text("Someone out there")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                Text("SENT US A\nMESSAGE")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.vibrantCyan)
            }
            .multilineTextAlignment(.center)

            Text("From billions of miles away.")
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundStyle(AppTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, AppTheme.Layout.padding)
        .scrollTransition { content, phase in
            content
                .opacity(phase.isIdentity ? 1 : 0)
                .scaleEffect(phase.isIdentity ? 1 : 0.94)
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Wow Fact Block
    // ══════════════════════════════════════════════════════════

    private var wowFactBlock: some View {
        VStack(spacing: 20) {
            FloatingIconBubble(icon: "sparkles", color: accent)

            VStack(spacing: 6) {
                Text("In 1977 scientists heard")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                Text("THE \"WOW!\"\nSIGNAL")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundStyle(accent)
            }
            .multilineTextAlignment(.center)

            Text("72 seconds of radio waves from deep space.\nWe still don't know who sent it.")
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundStyle(AppTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .padding(.horizontal, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, AppTheme.Layout.padding)
        .scrollTransition { content, phase in
            content
                .opacity(phase.isIdentity ? 1 : 0)
                .scaleEffect(phase.isIdentity ? 1 : 0.94)
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Ada Quote Block
    // ══════════════════════════════════════════════════════════

    private var adaQuoteBlock: some View {
        HStack(alignment: .center, spacing: 14) {
            Image("ada_mascot_pastel")
                .resizable()
                .scaledToFit()
                .frame(width: 160)
                .shadow(color: accent.opacity(0.15), radius: 14, y: 8)
                .offset(y: adaFloat)

            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: "quote.opening")
                    .font(.title2)
                    .foregroundStyle(accent)

                Text("I intercepted it!\nI need a real programmer to help me decode it.")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .lineSpacing(4)
            }
            .padding(18)
            .background(Color.white.opacity(0.85))
            .clipShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: 4, bottomLeadingRadius: 24,
                    bottomTrailingRadius: 24, topTrailingRadius: 24,
                    style: .continuous
                )
            )
            .overlay(
                UnevenRoundedRectangle(
                    topLeadingRadius: 4, bottomLeadingRadius: 24,
                    bottomTrailingRadius: 24, topTrailingRadius: 24,
                    style: .continuous
                )
                .stroke(Color.white, lineWidth: 1.5)
            )
            .shadow(color: Color.black.opacity(0.06), radius: 10, y: 4)
            .opacity(greetingAppeared ? 1 : 0)
            .scaleEffect(greetingAppeared ? 1 : 0.85)
            .offset(y: greetingAppeared ? 0 : 12)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, AppTheme.Layout.padding)
        .scrollTransition { content, phase in
            content.opacity(phase.isIdentity ? 1 : 0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
                greetingAppeared = true
            }
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Code Block
    // ══════════════════════════════════════════════════════════

    private var codeBlock: some View {
        VStack(spacing: 20) {
            FloatingIconBubble(icon: "chevron.left.forwardslash.chevron.right", color: AppTheme.Colors.vibrantLilac)

            VStack(spacing: 6) {
                Text("Ada wrote the very")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                Text("FIRST ALGORITHM")
                    .font(.system(size: 36, weight: .black, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.vibrantLilac)
            }
            .multilineTextAlignment(.center)

            Text("In 1843. On paper.\nThe computer to run it didn't exist yet —\nshe invented the idea anyway.")
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundStyle(AppTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .padding(.horizontal, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, AppTheme.Layout.padding)
        .scrollTransition { content, phase in
            content
                .opacity(phase.isIdentity ? 1 : 0)
                .scaleEffect(phase.isIdentity ? 1 : 0.94)
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - CTA Section
    // ══════════════════════════════════════════════════════════

    private var ctaSection: some View {
        VStack(spacing: 22) {
            Text("Ready, Programmer?")
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(AppTheme.Colors.textPrimary)
                .multilineTextAlignment(.center)

            Text("Point your camera at the night sky\nand capture a signal.")
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundStyle(AppTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            PrimaryButton(
                title: "Capture the Sky!",
                icon: "sparkles.tv.fill",
                color: accent
            ) {
                HapticManager.shared.playSuccess()
                showSkyCapture = true
            }
            .padding(.horizontal, 16)

            Button {
                HapticManager.shared.playTap()
                onComplete()
            } label: {
                Text("Continue without capture →")
                    .font(AppTheme.Fonts.caption).fontWeight(.bold)
                    .foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.45))
            }
        }
        .padding(.horizontal, AppTheme.Layout.padding)
        .padding(.bottom, 40)
        .scrollTransition { content, phase in
            content
                .opacity(phase.isIdentity ? 1 : 0)
                .scaleEffect(phase.isIdentity ? 1 : 0.92)
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Mission HUD
    // ══════════════════════════════════════════════════════════

    private var missionHUD: some View {
        HStack {
            Button {
                HapticManager.shared.playTap()
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.headline.bold())
                    .foregroundStyle(AppTheme.Colors.textPrimary.opacity(0.5))
                    .frame(width: 42, height: 42)
                    .background(Color.white.opacity(0.85))
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.06), radius: 4, y: 2)
            }

            Spacer()

            HStack(spacing: 6) {
                Image(systemName: "star.circle.fill")
                    .font(.system(size: 15))
                    .foregroundStyle(accent)
                Text("Mission 01")
                    .font(AppTheme.Fonts.caption).fontWeight(.bold)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
            }
            .padding(.horizontal, 14).padding(.vertical, 9)
            .background(Color.white.opacity(0.8))
            .clipShape(Capsule())
            .shadow(color: Color.black.opacity(0.05), radius: 5, y: 2)

            Spacer()

            ZStack {
                Circle().stroke(Color.gray.opacity(0.12), lineWidth: 3).frame(width: 38, height: 38)
                Circle().trim(from: 0, to: scrollProgress)
                    .stroke(accent, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 38, height: 38).rotationEffect(.degrees(-90))
                    .animation(AppTheme.Animations.smooth, value: scrollProgress)
                Text("\(Int(scrollProgress * 100))")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textPrimary)
            }
        }
        .padding(.horizontal, 18).padding(.top, 10).padding(.bottom, 6)
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - Local Types
// ═══════════════════════════════════════════════════════════════

private struct SpaceScrollKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

// ── ScrollHintView ──────────────────────────────────────────────
// Animated downward chevrons shown at the top of the scroll.
// Disappears automatically once the user starts scrolling.

private struct ScrollHintView: View {
    @State private var bouncing = false

    var body: some View {
        VStack(spacing: 2) {
            Text("Scroll to discover")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.55))

            VStack(spacing: 0) {
                ForEach(0..<3, id: \.self) { i in
                    Image(systemName: "chevron.down")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(AppTheme.Colors.vibrantPink.opacity(i == 0 ? 0.3 : i == 1 ? 0.6 : 1.0))
                }
            }
            .offset(y: bouncing ? 4 : 0)
            .animation(
                .easeInOut(duration: 0.9).repeatForever(autoreverses: true),
                value: bouncing
            )
        }
        .onAppear { bouncing = true }
    }
}

struct TypewriterText: View {
    let fullText: String
    let font: Font
    let color: Color
    var charDelay: Double = 0.05
    var lineSpacing: CGFloat = 6

    @State private var displayedText: String = ""
    @State private var timer: Timer?
    @State private var charIndex: Int = 0

    var body: some View {
        Text(displayedText)
            .font(font)
            .foregroundStyle(color)
            .lineSpacing(lineSpacing)
            .onAppear { if displayedText.isEmpty { startTyping() } }
            .onDisappear { timer?.invalidate() }
    }

    private func startTyping() {
        charIndex = 0
        displayedText = ""
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: charDelay, repeats: true) { t in
            if charIndex < fullText.count {
                let index = fullText.index(fullText.startIndex, offsetBy: charIndex)
                displayedText.append(fullText[index])
                charIndex += 1
                if charIndex % 4 == 0 { HapticManager.shared.selection() }
            } else {
                t.invalidate()
            }
        }
    }
}
