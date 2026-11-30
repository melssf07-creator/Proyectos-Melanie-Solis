import SwiftUI

// ═══════════════════════════════════════════════════════════════
// MARK: - OnboardingOverlayView
// ═══════════════════════════════════════════════════════════════

struct OnboardingOverlayView: View {
    @Binding var hasCompleted: Bool
    @State private var currentPage = 0

    var body: some View {
        ZStack {
            Color.black.opacity(0.4)
                .background(.ultraThinMaterial)
                .ignoresSafeArea()
                .allowsHitTesting(true)

            TabView(selection: $currentPage) {

                // PAGE 01: Welcome
                OnboardingCardLight(
                    icon: "👩🏾‍🔬",
                    isEmoji: true,
                    title: "Welcome Home!",
                    description: "HerLAB is your **safe space** to dream, build, and discover. The world is waiting for your **brilliant mind**.",
                    accentColor: AppTheme.Colors.vibrantPink,
                    tag: 0
                )

                // PAGE 02: Profile
                OnboardingCardLight(
                    icon: "line.3.horizontal",
                    isEmoji: false,
                    title: "Claim Your Space",
                    description: "Tap the menu to set up your **profile**. Choose your avatar, and step into your **true power** as a Lead Engineer.",
                    accentColor: AppTheme.Colors.vibrantCyan,
                    tag: 1
                )

                // PAGE 03: Journal
                OnboardingCardLight(
                    icon: "text.book.closed.fill",
                    isEmoji: false,
                    title: "Scientific Power",
                    description: "Inside your Journal, unlock your superpower: **curiosity**. Ask, observe, and **question everything**.",
                    accentColor: AppTheme.Colors.vibrantMint,
                    tag: 2
                )

                // PAGE 04: Leveling (NEW)
                OnboardingCardLight(
                    icon: "⭐",
                    isEmoji: true,
                    title: "Level Up!",
                    description: "Every mission you complete earns you **XP**. The more you explore, the higher you climb. Don't fear mistakes — they're just **stepping stones**.",
                    accentColor: AppTheme.Colors.vibrantLilac,
                    tag: 3
                )

                // PAGE 05: Final Motivation
                OnboardingCardLight(
                    icon: "🌟",
                    isEmoji: true,
                    title: "You Are Unstoppable",
                    description: "Don't fear failure — **embrace it**. Every mistake is a stepping stone to **changing the world**.",
                    accentColor: AppTheme.Colors.vibrantPink,
                    tag: 4,
                    isLastPage: true
                ) {
                    finalizarOnboarding()
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            .padding(.bottom, 40)
        }
    }

    private func finalizarOnboarding() {
        HapticManager.shared.playLevelUp()
        withAnimation(.easeInOut(duration: 0.6)) {
            hasCompleted = true
        }
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - Onboarding Card
// ═══════════════════════════════════════════════════════════════

struct OnboardingCardLight: View {
    let icon: String
    let isEmoji: Bool
    let title: String
    let description: String
    let accentColor: Color
    let tag: Int
    var isLastPage: Bool = false
    var action: (() -> Void)? = nil

    @State private var isBouncing = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 36) {
                ZStack {
                    Circle()
                        .fill(accentColor.opacity(0.15))
                        .frame(width: 120, height: 120)

                    if isEmoji {
                        Text(icon)
                            .font(.system(size: isBouncing ? 85 : 80))
                            .offset(y: isBouncing ? -6 : 6)
                            .animation(.easeInOut(duration: 1.5).repeatForever(), value: isBouncing)
                    } else {
                        Image(systemName: icon)
                            .font(.system(size: 60, weight: .light))
                            .foregroundStyle(accentColor)
                            .offset(y: isBouncing ? -6 : 6)
                            .shadow(color: accentColor.opacity(0.4), radius: 10)
                    }
                }
                .frame(height: 120)

                VStack(spacing: 20) {
                    Text(title)
                        .font(.system(size: 32, weight: .heavy, design: .rounded))
                        .foregroundStyle(AppTheme.Colors.textPrimary)
                        .multilineTextAlignment(.center)
                        .tracking(0.5)

                    Text(getAttributedString(from: description))
                        .font(.system(size: 19, weight: .medium, design: .rounded))
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(6)
                }

                if isLastPage {
                    Button {
                        action?()
                    } label: {
                        HStack(spacing: 12) {
                            Text("I'm Ready to Build!")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                            Image(systemName: "sparkles")
                                .font(.system(size: 20, weight: .bold))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(
                            LinearGradient(
                                colors: [accentColor, AppTheme.Colors.vibrantCyan],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                        .clipShape(Capsule())
                        .shadow(color: accentColor.opacity(0.4), radius: 12, y: 6)
                    }
                    .buttonStyle(ScaleButtonStyle())
                    .padding(.top, 10)
                } else {
                    Color.clear.frame(height: 64).padding(.top, 10)
                }
            }
            .padding(36)
            .background(Color.white.opacity(0.95))
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
            .shadow(color: Color.black.opacity(0.15), radius: 30, y: 15)
            .padding(.horizontal, 24)

            Spacer()
        }
        .tag(tag)
        .onAppear {
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                isBouncing = true
            }
        }
    }

    private func getAttributedString(from markdown: String) -> AttributedString {
        do {
            var attributed = try AttributedString(markdown: markdown)
            for run in attributed.runs {
                if let intent = run.inlinePresentationIntent, intent.contains(.stronglyEmphasized) {
                    attributed[run.range].foregroundColor = accentColor
                    attributed[run.range].font = .system(size: 19, weight: .heavy, design: .rounded)
                }
            }
            return attributed
        } catch {
            return AttributedString(markdown)
        }
    }
}
