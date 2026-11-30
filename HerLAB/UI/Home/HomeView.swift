import SwiftUI

struct HomeView: View {
    @EnvironmentObject var gameManager: GamificationManager

    @State private var headerAppeared = false
    @State private var showMenu = false
    @State private var showJournal = false
    @State private var showDiscoveries = false
    @State private var showProfile = false
    @State private var selectedModule: LabModule? = nil

    private let modules = LabCatalog.modules
    private let zigzagAmount: CGFloat = 20

    var body: some View {
        ZStack {
            // ── Layer 1: Main content ──
            VStack(spacing: 0) {
                headerSection
                    .opacity(headerAppeared ? 1 : 0)
                    .offset(y: headerAppeared ? 0 : -20)
                mapSection
            }

            // ── Layer 2: Side menu ──
            SideMenuView(
                isOpen: $showMenu,
                onNewJournal:  { showJournal = true },
                onDiscoveries: { showDiscoveries = true },
                onProfile:     { showProfile = true }
            )
            .zIndex(10)

            // ── Layer 3: Onboarding (first launch only) ──
            if !gameManager.hasCompletedOnboarding {
                OnboardingOverlayView(hasCompleted: $gameManager.hasCompletedOnboarding)
                    .zIndex(20)
                    .transition(.opacity)
            }
        }
        .background { CleanBackgroundView() }
        .sheet(isPresented: $showJournal) {
            JournalView().environmentObject(gameManager)
        }
        .sheet(isPresented: $showDiscoveries) {
            DiscoveriesView().environmentObject(gameManager)
        }
        .sheet(isPresented: $showProfile) {
            ProfileEditView().environmentObject(gameManager)
        }
        .fullScreenCover(item: $selectedModule) { module in
            MissionRouter.destination(for: module, gameManager: gameManager)
                .environmentObject(gameManager)
        }
        .onAppear {
            withAnimation(AppTheme.Animations.bouncy.delay(0.2)) {
                headerAppeared = true
            }
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Header
    // ══════════════════════════════════════════════════════════

    private var headerSection: some View {
        HStack(alignment: .center, spacing: 14) {
            Button {
                HapticManager.shared.impact(.medium)
                withAnimation { showMenu = true }
            } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.title3.bold())
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .frame(width: 46, height: 46)
                    .background(Color.white.opacity(0.9))
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.08), radius: 6, y: 3)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(gameManager.userName)
                    .font(AppTheme.Fonts.headline)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .lineLimit(1)
                Text(gameManager.getLevelTitle())
                    .font(AppTheme.Fonts.micro)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
            }

            Spacer()

            compactXPBadge
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(Color.white.opacity(0.6))
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 12, y: 4)
        .padding(.horizontal, 14)
        .padding(.top, 8)
    }

    private var compactXPBadge: some View {
        HStack(spacing: 10) {
            HStack(spacing: 3) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(.orange)
                Text("\(gameManager.streakDays)")
                    .font(AppTheme.Fonts.caption2).fontWeight(.bold)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
            }

            // Level ring — uses computed xpFraction (totalXP % 850 / 850)
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.12), lineWidth: 3)
                    .frame(width: 40, height: 40)
                Circle()
                    .trim(from: 0, to: gameManager.xpFraction)
                    .stroke(
                        LinearGradient(
                            colors: [AppTheme.Colors.vibrantPink, AppTheme.Colors.vibrantLilac],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 3, lineCap: .round)
                    )
                    .frame(width: 40, height: 40)
                    .rotationEffect(.degrees(-90))
                    .animation(AppTheme.Animations.smooth, value: gameManager.xpFraction)
                Text("\(gameManager.level)")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.Colors.vibrantLilac)
            }
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Map
    // ══════════════════════════════════════════════════════════

    private var mapSection: some View {
        ScrollView(.vertical, showsIndicators: false) {
            ZStack {
                DuolingoPathView(
                    nodeCount: modules.count,
                    nodeSpacing: AppTheme.Layout.nodeSpacing,
                    zigzagOffset: zigzagAmount
                )

                VStack(spacing: AppTheme.Layout.nodeSpacing) {
                    ForEach(Array(modules.enumerated()), id: \.element.id) { index, module in
                        let progress = gameManager.progress(for: module.id)

                        LabNodeRow(
                            module: module,
                            progress: progress,
                            index: index,
                            zigzagOffset: zigzagAmount,
                            onTap: {
                                HapticManager.shared.impact(.medium)
                                if !progress.isLocked { selectedModule = module }
                            }
                        )
                        .id(module.id)
                    }
                }
                .padding(.top, 40)
            }
            .padding(.horizontal, 50)
            .padding(.bottom, 120)
        }
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - LabNodeRow
// ═══════════════════════════════════════════════════════════════

private struct LabNodeRow: View {
    let module: LabModule
    let progress: LabProgress
    let index: Int
    let zigzagOffset: CGFloat
    let onTap: () -> Void

    private var isEven: Bool { index % 2 == 0 }
    private var offset: CGFloat { isEven ? -zigzagOffset : zigzagOffset }

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            if !isEven { Spacer() }

            VStack(spacing: 8) {
                Button(action: onTap) {
                    GamifiedLabIcon(module: module, progress: progress)
                }
                .disabled(progress.isLocked)
                .buttonStyle(ScaleButtonStyle())

                Text(module.title)
                    .font(AppTheme.Fonts.caption2.bold())
                    .multilineTextAlignment(.center)
                    .foregroundStyle(
                        progress.isLocked
                            ? AppTheme.Colors.textPrimary.opacity(0.4)
                            : AppTheme.Colors.textPrimary
                    )
                    .frame(width: 120)
            }
            .frame(width: AppTheme.Layout.nodeSize + 20)

            if isEven { Spacer() }
        }
        .overlay(
            ProgressInfoCard(module: module, progress: progress)
                .opacity(progress.isLocked ? 0.5 : 1.0)
                .offset(x: isEven ? 105 : -105, y: 10)
        )
        .offset(x: offset)
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - DuolingoPathView
// ═══════════════════════════════════════════════════════════════

private struct DuolingoPathView: View {
    let nodeCount: Int
    let nodeSpacing: CGFloat
    let zigzagOffset: CGFloat
    @State private var drawProgress: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let midX = geo.size.width / 2
            let path = buildPath(midX: midX)

            path.trim(from: 0, to: drawProgress)
                .stroke(
                    Color.white.opacity(0.6),
                    style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round, dash: [12, 12])
                )
        }
        .frame(height: CGFloat(nodeCount) * (AppTheme.Layout.nodeSize + nodeSpacing) + 100)
        .onAppear {
            withAnimation(.easeOut(duration: max(1.5, Double(nodeCount) * 0.3)).delay(0.5)) {
                drawProgress = 1.0
            }
        }
    }

    private func buildPath(midX: CGFloat) -> Path {
        Path { path in
            let startY: CGFloat = 40 + AppTheme.Layout.nodeSize / 2

            for i in 0..<nodeCount {
                let isEven = i % 2 == 0
                let x = midX + (isEven ? -zigzagOffset : zigzagOffset)
                let y = startY + CGFloat(i) * (AppTheme.Layout.nodeSize + nodeSpacing)

                if i == 0 {
                    path.move(to: CGPoint(x: x, y: y))
                } else {
                    let prevEven = (i - 1) % 2 == 0
                    let prevX = midX + (prevEven ? -zigzagOffset : zigzagOffset)
                    let prevY = startY + CGFloat(i - 1) * (AppTheme.Layout.nodeSize + nodeSpacing)
                    let controlY = (prevY + y) / 2

                    path.addCurve(
                        to: CGPoint(x: x, y: y),
                        control1: CGPoint(x: prevX, y: controlY),
                        control2: CGPoint(x: x, y: controlY)
                    )
                }
            }

            let lastIndex = nodeCount - 1
            let isLastEven = lastIndex % 2 == 0
            let lastX = midX + (isLastEven ? -zigzagOffset : zigzagOffset)
            let lastY = startY + CGFloat(lastIndex) * (AppTheme.Layout.nodeSize + nodeSpacing)

            path.addQuadCurve(
                to: CGPoint(x: midX, y: lastY + 60),
                control: CGPoint(x: lastX, y: lastY + 30)
            )
        }
    }
}
