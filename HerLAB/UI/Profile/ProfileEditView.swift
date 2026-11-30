import SwiftUI

/// Engineer Terminal Profile with glassmorphism over vibrant background.
struct ProfileEditView: View {
    @EnvironmentObject var gameManager: GamificationManager
    @Environment(\.dismiss) var dismiss

    @State private var tempName: String = ""
    @State private var selectedAvatar: String = ""
    @State private var headerAppeared = false
    @State private var gridAppeared = false
    @State private var statsAppeared = false

    private let avatars = ["👩‍🔬", "👩‍🚀", "⚡️", "🤖", "🦄", "🧪", "🔬", "🔭", "💜", "✨", "🌟", "👩‍💻"]

    var body: some View {
        ZStack {
            CleanBackgroundView()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    headerView
                    avatarDisplay
                    nameField
                    avatarGrid
                    statsCard
                    saveButton
                    Spacer(minLength: 30)
                }
                .padding(.horizontal, 20)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .onAppear(perform: loadProfile)
    }

    // MARK: - Header
    private var headerView: some View {
        HStack {
            Button {
                HapticManager.shared.playTap()
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(Color.white.opacity(0.5))
            }

            Spacer()

            VStack(spacing: 2) {
                Text("SETTINGS")
                    .font(AppTheme.Fonts.micro)
                    .tracking(3)
                    .foregroundStyle(AppTheme.Colors.vibrantCyan)

                Text("Engineer Profile")
                    .font(AppTheme.Fonts.headline)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
            }

            Spacer()

            Circle().fill(.clear).frame(width: 30, height: 30)
        }
        .padding(.top, 20)
        .opacity(headerAppeared ? 1 : 0)
        .offset(y: headerAppeared ? 0 : -10)
        .onAppear {
            withAnimation(AppTheme.Animations.bouncy.delay(0.1)) {
                headerAppeared = true
            }
        }
    }

    // MARK: - Avatar Display
    private var avatarDisplay: some View {
        ZStack {
            // Decorative rings
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .stroke(Color.white.opacity(0.05 + Double(i) * 0.03), lineWidth: 1)
                    .frame(width: CGFloat(140 + i * 30), height: CGFloat(140 + i * 30))
            }

            // Level ring
            Circle()
                .trim(from: 0, to: gameManager.xpFraction)
                .stroke(
                    LinearGradient(
                        colors: [AppTheme.Colors.vibrantPink, AppTheme.Colors.vibrantCyan],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 4, lineCap: .round)
                )
                .frame(width: 130, height: 130)
                .rotationEffect(.degrees(-90))

            // Avatar background
            Circle()
                .fill(.ultraThinMaterial)
                .background(Circle().fill(AppTheme.Colors.glassCard))
                .overlay(Circle().stroke(AppTheme.Colors.glassBorder, lineWidth: 1))
                .frame(width: 120, height: 120)

            Text(selectedAvatar)
                .font(.system(size: 60))
                .shadow(color: .black.opacity(0.2), radius: 4)

            // Level Badge
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Text("Lv.\(gameManager.level)")
                        .font(AppTheme.Fonts.micro)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [AppTheme.Colors.vibrantLilac, AppTheme.Colors.vibrantCyan],
                                        startPoint: .leading, endPoint: .trailing
                                    )
                                )
                                .shadow(color: AppTheme.Colors.vibrantLilac.opacity(0.5), radius: 6)
                        )
                }
            }
            .frame(width: 130, height: 130)
        }
        .frame(height: 200)
    }

    // MARK: - Name Field
    private var nameField: some View {
        GlassCard(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Label("ENGINEER NAME", systemImage: "person.text.rectangle")
                    .font(AppTheme.Fonts.micro)
                    .tracking(1.5)
                    .foregroundStyle(AppTheme.Colors.vibrantCyan)

                TextField("Ex: Scientist Sofi", text: $tempName)
                    .font(AppTheme.Fonts.headerSmall)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .tint(AppTheme.Colors.vibrantCyan)
                    .textInputAutocapitalization(.words)
                    .onChange(of: tempName) { _, _ in
                        HapticManager.shared.selection()
                    }
            }
        }
    }

    // MARK: - Avatar Grid
    private var avatarGrid: some View {
        GlassCard(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Label("SELECT AVATAR", systemImage: "face.smiling")
                    .font(AppTheme.Fonts.micro)
                    .tracking(1.5)
                    .foregroundStyle(AppTheme.Colors.vibrantCyan)

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 6),
                    spacing: 14
                ) {
                    ForEach(Array(avatars.enumerated()), id: \.offset) { index, avatar in
                        let isSelected = selectedAvatar == avatar

                        Button {
                            withAnimation(AppTheme.Animations.snappy) {
                                selectedAvatar = avatar
                            }
                            HapticManager.shared.selection()
                        } label: {
                            Text(avatar)
                                .font(.system(size: 32))
                                .frame(width: 50, height: 50)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(isSelected
                                              ? AppTheme.Colors.vibrantCyan.opacity(0.2)
                                              : Color.white.opacity(0.08))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(
                                            isSelected ? AppTheme.Colors.vibrantCyan : Color.clear,
                                            lineWidth: 2.5
                                        )
                                )
                                .scaleEffect(isSelected ? 1.12 : 1.0)
                                .shadow(
                                    color: isSelected ? AppTheme.Colors.vibrantCyan.opacity(0.4) : .clear,
                                    radius: 8
                                )
                        }
                        .opacity(gridAppeared ? 1 : 0)
                        .offset(y: gridAppeared ? 0 : 15)
                        .animation(
                            AppTheme.Animations.bouncy.delay(Double(index) * 0.04),
                            value: gridAppeared
                        )
                    }
                }
            }
        }
        .onAppear {
            withAnimation { gridAppeared = true }
        }
    }

    // MARK: - Stats Card
    private var statsCard: some View {
        GlassCard(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Label("ACHIEVEMENT BOARD", systemImage: "chart.bar.fill")
                    .font(AppTheme.Fonts.micro)
                    .tracking(1.5)
                    .foregroundStyle(AppTheme.Colors.vibrantCyan)

                HStack(spacing: 16) {
                    StatItem(icon: "flame.fill", value: "\(gameManager.streakDays)", label: "Streak", color: .orange)
                    StatItem(icon: "star.fill", value: "\(gameManager.totalStars)", label: "Stars", color: .yellow)
                    StatItem(icon: "flask.fill", value: "\(gameManager.totalExperiments)", label: "Experiments", color: AppTheme.Colors.vibrantMint)
                    StatItem(icon: "bolt.fill", value: "\(Int(gameManager.currentXP))", label: "XP", color: AppTheme.Colors.vibrantCyan)
                }
            }
        }
        .opacity(statsAppeared ? 1 : 0)
        .offset(y: statsAppeared ? 0 : 20)
        .onAppear {
            withAnimation(AppTheme.Animations.bouncy.delay(0.3)) {
                statsAppeared = true
            }
        }
    }

    // MARK: - Save Button
    private var saveButton: some View {
        PrimaryButton(
            title: "Save Settings",
            icon: "checkmark.circle.fill",
            color: AppTheme.Colors.neonPink
        ) {
            gameManager.updateProfile(name: tempName, avatar: selectedAvatar, isEmoji: true)
            dismiss()
        }
        .padding(.horizontal, 10)
    }

    // MARK: - Helpers
    private func loadProfile() {
        tempName = gameManager.userName
        selectedAvatar = gameManager.isAvatarEmoji ? gameManager.userAvatar : "👩‍🔬"
    }
}

// MARK: - StatItem
private struct StatItem: View {
    let icon: String
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(color)
                .shadow(color: color.opacity(0.5), radius: 4)

            Text(value)
                .font(AppTheme.Fonts.headline)
                .fontWeight(.bold)
                .foregroundStyle(AppTheme.Colors.textPrimary)

            Text(label)
                .font(AppTheme.Fonts.micro)
                .foregroundStyle(AppTheme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}
