import SwiftUI

// ═══════════════════════════════════════════════════════════════
// MARK: - SideMenuView
// ═══════════════════════════════════════════════════════════════

struct SideMenuView: View {
    @EnvironmentObject var gameManager: GamificationManager
    @Binding var isOpen: Bool

    var onNewJournal: () -> Void
    var onDiscoveries: () -> Void
    var onProfile: () -> Void

    @State private var itemsAppeared = false
    private let menuWidth: CGFloat = 280

    var body: some View {
        ZStack(alignment: .leading) {
            if isOpen {
                Color.black.opacity(0.35)
                    .ignoresSafeArea()
                    .onTapGesture { close() }
                    .transition(.opacity)
            }

            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    menuHeader
                    Divider().background(Color.white.opacity(0.2)).padding(.horizontal, 20)
                    menuOptions
                    Spacer()
                    menuFooter
                }
                .frame(width: menuWidth)
                .background(
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .background(Color.white.opacity(0.85))
                        .ignoresSafeArea()
                )
                .shadow(color: Color.black.opacity(0.15), radius: 20, x: 5)
                .offset(x: isOpen ? 0 : -menuWidth - 20)

                Spacer()
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.82), value: isOpen)
        .onChange(of: isOpen) { _, newValue in
            if newValue {
                withAnimation(AppTheme.Animations.bouncy.delay(0.15)) {
                    itemsAppeared = true
                }
            } else {
                itemsAppeared = false
            }
        }
    }

    // MARK: - Header

    private var menuHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) {
                AvatarView(
                    avatar: gameManager.userAvatar,
                    isEmoji: gameManager.isAvatarEmoji,
                    size: 56
                )

                VStack(alignment: .leading, spacing: 3) {
                    Text(gameManager.userName)
                        .font(AppTheme.Fonts.headline)
                        .foregroundStyle(AppTheme.Colors.textPrimary)
                    Text("Level \(gameManager.level) · \(gameManager.getLevelTitle())")
                        .font(AppTheme.Fonts.micro)
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                        .lineLimit(1)
                }
            }

            // XP progress bar — fills based on xpFraction (totalXP % 850 / 850)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.gray.opacity(0.12)).frame(height: 5)
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.Colors.vibrantPink, AppTheme.Colors.vibrantLilac],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                        .frame(width: max(0, geo.size.width * gameManager.xpFraction), height: 5)
                        .animation(AppTheme.Animations.smooth, value: gameManager.xpFraction)
                }
            }
            .frame(height: 5)

            HStack {
                // Shows XP towards current level / 850
                Text("\(Int(gameManager.currentXP))/\(Int(gameManager.xpToNextLevel)) XP")
                    .font(AppTheme.Fonts.micro)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                Spacer()
                HStack(spacing: 3) {
                    Image(systemName: "flame.fill").font(.system(size: 10))
                        .foregroundStyle(.orange)
                    Text("\(gameManager.streakDays) day streak")
                        .font(AppTheme.Fonts.micro)
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                }
            }
        }
        .padding(20)
        .padding(.top, 10)
    }

    // MARK: - Menu Options

    private var menuOptions: some View {
        VStack(spacing: 4) {
            menuItem(
                icon: "plus.circle.fill",
                label: "New Journal Entry",
                color: AppTheme.Colors.vibrantPink,
                index: 0
            ) {
                close()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { onNewJournal() }
            }

            menuItem(
                icon: "lightbulb.max.fill",
                label: "My Discoveries",
                color: AppTheme.Colors.vibrantCyan,
                badge: gameManager.journalEntries.count > 0
                    ? "\(gameManager.journalEntries.count)" : nil,
                index: 1
            ) {
                close()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { onDiscoveries() }
            }

            menuItem(
                icon: "person.crop.circle.fill",
                label: "My Profile",
                color: AppTheme.Colors.vibrantLilac,
                index: 2
            ) {
                close()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { onProfile() }
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 16)
    }

    // MARK: - Footer

    private var menuFooter: some View {
        VStack(spacing: 6) {
            Divider().background(Color.white.opacity(0.2)).padding(.horizontal, 20)
            HStack(spacing: 6) {
                Image(systemName: "atom")
                    .font(.system(size: 14))
                    .foregroundStyle(AppTheme.Colors.vibrantLilac.opacity(0.5))
                Text("HerLAB")
                    .font(AppTheme.Fonts.caption2)
                    .foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.5))
                Text("·")
                    .foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.3))
                Text("Science for brilliant girls")
                    .font(AppTheme.Fonts.micro)
                    .foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.4))
                    .italic()
            }
            .padding(.bottom, 30)
        }
    }

    // MARK: - Menu Item Builder

    private func menuItem(
        icon: String,
        label: String,
        color: Color,
        badge: String? = nil,
        index: Int,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            HapticManager.shared.impact(.light)
            action()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(color)
                    .frame(width: 36, height: 36)
                    .background(color.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                Text(label)
                    .font(AppTheme.Fonts.headline)
                    .foregroundStyle(AppTheme.Colors.textPrimary)

                Spacer()

                if let badge {
                    Text(badge)
                        .font(AppTheme.Fonts.micro).fontWeight(.bold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Capsule().fill(color))
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.gray.opacity(0.3))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.01))
            )
        }
        .buttonStyle(ScaleButtonStyle())
        .opacity(itemsAppeared ? 1 : 0)
        .offset(x: itemsAppeared ? 0 : -30)
        .animation(
            AppTheme.Animations.bouncy.delay(Double(index) * 0.06),
            value: itemsAppeared
        )
    }

    private func close() {
        HapticManager.shared.playTap()
        withAnimation { isOpen = false }
    }
}
