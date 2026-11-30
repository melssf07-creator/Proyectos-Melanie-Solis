import SwiftUI

// ═══════════════════════════════════════════════════════════════
// MARK: - AdeleMissionIntroView v3.0 — Kids UX Overhaul
// ═══════════════════════════════════════════════════════════════

struct AdeleMissionIntroView: View {
    let onStartLearning: () -> Void
    @Environment(\.dismiss) var dismiss

    @State private var scrollOffset: CGFloat = 0
    @State private var adeleFloat: CGFloat = 0
    @State private var greetingAppeared = false

    private let scrollRef: CGFloat = 800
    private var scrollProgress: CGFloat {
        min(max(-scrollOffset / scrollRef, 0), 1)
    }

    private let accent = AppTheme.Colors.vibrantPink

    var body: some View {
        ZStack {
            CleanBackgroundView()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 0) {
                    GeometryReader { geo in
                        Color.clear.preference(
                            key: AdeleScrollKey.self,
                            value: geo.frame(in: .named("adeleScroll")).minY
                        )
                    }
                    .frame(height: 0)

                    VStack(spacing: 60) {
                        Color.clear.frame(height: 60)

                        titleSection
                        adeleHeroCard
                        cablesBlock
                        eniacPhoto

                        CleanFactCard(
                            label: "BRAIN MANUAL",
                            icon: "book.closed.fill",
                            color: accent,
                            text: "She wrote the very first rulebook to explain how the computer's 'brain' worked.",
                            source: "ENIAC, 1946"
                        )

                        adeleGreetingBlock
                        teamBlock
                        ctaSection

                        Color.clear.frame(height: 60)
                    }
                }
            }
            .coordinateSpace(name: "adeleScroll")
            .onPreferenceChange(AdeleScrollKey.self) { scrollOffset = $0 }
            .overlay(alignment: .top) { missionHUD }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                adeleFloat = -5
            }
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Title
    // ══════════════════════════════════════════════════════════

    private var titleSection: some View {
        VStack(spacing: 24) {
            PulsingIcon(
                icon: "bolt.fill",
                colors: [accent, AppTheme.Colors.vibrantLilac]
            )

            VStack(spacing: 10) {
                Text("MISSION 02")
                    .font(AppTheme.Fonts.caption).fontWeight(.bold)
                    .tracking(6)
                    .foregroundStyle(accent)

                Text("The Architects\nof Logic")
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, AppTheme.Layout.padding)
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Hero Card
    // ══════════════════════════════════════════════════════════

    private var adeleHeroCard: some View {
        HStack(spacing: 14) {
            Image("welcome_adele")
                .resizable()
                .scaledToFit()
                .frame(height: 110)
                .shadow(color: .black.opacity(0.1), radius: 6, y: 4)
                .offset(y: adeleFloat)

            VStack(alignment: .leading, spacing: 6) {
                Text("Adele Goldstine")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textPrimary)

                Text("The Logic Architect")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(accent)

                Text("She taught computers\nhow to think!")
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
        .shadow(color: AppTheme.Colors.glassShadow, radius: 12, y: 5)
        .padding(.horizontal, AppTheme.Layout.padding)
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Cables Block
    // ══════════════════════════════════════════════════════════

    private var cablesBlock: some View {
        VStack(spacing: 20) {
            FloatingIconBubble(icon: "cable.connector.horizontal", color: AppTheme.Colors.vibrantCyan)

            VStack(spacing: 6) {
                Text("Programming meant")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                Text("CONNECTING CABLES")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.vibrantCyan)
            }
            .multilineTextAlignment(.center)

            Text("She moved giant switches to guide electricity. Just like a puzzle!")
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundStyle(AppTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 16)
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
    // MARK: - ENIAC Photo
    // ══════════════════════════════════════════════════════════

    private var eniacPhoto: some View {
        VStack(spacing: 12) {
            Image("ENIAC")
                .resizable()
                .scaledToFit()
                .frame(maxHeight: 200)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous)
                        .stroke(Color.white.opacity(0.6), lineWidth: 1.5)
                )
                .shadow(color: AppTheme.Colors.glassShadow, radius: 12, y: 6)

            Text("The first computer, 1945")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.8))
        }
        .padding(.horizontal, AppTheme.Layout.padding)
        .scrollTransition { content, phase in
            content
                .opacity(phase.isIdentity ? 1 : 0)
                .scaleEffect(phase.isIdentity ? 1 : 0.92)
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Adele Greeting
    // ══════════════════════════════════════════════════════════

    private var adeleGreetingBlock: some View {
        HStack(alignment: .center, spacing: 14) {
            Image("medio_adele")
                .resizable()
                .scaledToFit()
                .frame(width: 170)
                .shadow(color: accent.opacity(0.15), radius: 14, y: 8)
                .offset(y: adeleFloat)

            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: "quote.opening")
                    .font(.title2)
                    .foregroundStyle(accent)

                Text("It's so great to meet brilliant girls like you!")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .lineSpacing(4)
            }
            .padding(20)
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
    // MARK: - Team Block
    // ══════════════════════════════════════════════════════════

    private var teamBlock: some View {
        VStack(spacing: 20) {
            FloatingIconBubble(icon: "person.3.fill", color: AppTheme.Colors.vibrantLilac)

            VStack(spacing: 4) {
                Text("She led the")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                Text("FIRST TEAM")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.vibrantLilac)
                Text("of Programmers")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.textPrimary)
            }
            .multilineTextAlignment(.center)

            Text("Adele hired 6 super-smart women to code with her. Girl power!")
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundStyle(AppTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 16)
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
    // MARK: - CTA
    // ══════════════════════════════════════════════════════════

    private var ctaSection: some View {
        VStack(spacing: 26) {
            Text("Ready to be an Architect?")
                .font(.system(size: 24, weight: .black, design: .rounded))
                .foregroundStyle(AppTheme.Colors.textPrimary)
                .multilineTextAlignment(.center)

            Text("Adele connected cables.\nNow it's your turn to connect logic gates!")
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundStyle(AppTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            PrimaryButton(
                title: "Let's learn!",
                icon: "bolt.heart.fill",
                color: accent
            ) {
                HapticManager.shared.playLevelUp()
                onStartLearning()
            }
            .padding(.horizontal, 16)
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
    // MARK: - HUD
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
// MARK: - Preference Key (local — only used in this file)
// ═══════════════════════════════════════════════════════════════

private struct AdeleScrollKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}
