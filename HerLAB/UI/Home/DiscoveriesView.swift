


import SwiftUI

// ═══════════════════════════════════════════════════════════════
// MARK: - DiscoveriesView (Science Wall)
// ═══════════════════════════════════════════════════════════════
//
// A curated gallery of the scientist's key discoveries,
// pulled from journalEntries. Shows only the "eureka moment"
// (resultText) — not the full journal.

struct DiscoveriesView: View {
    @EnvironmentObject var gameManager: GamificationManager
    @Environment(\.dismiss) var dismiss

    @State private var headerAppeared = false
    @State private var cardsAppeared = false

    var body: some View {
        ZStack {
            CleanBackgroundView()

            VStack(spacing: 0) {
                header
                
                if gameManager.journalEntries.isEmpty {
                    emptyState
                } else {
                    discoveryList
                }
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 14) {
            Button {
                HapticManager.shared.playTap()
                dismiss()
            } label: {
                Image(systemName: "arrow.left")
                    .font(.title3.bold())
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial)
                    .background(Color.white.opacity(0.8))
                    .clipShape(Circle())
                    .shadow(color: Color.black.opacity(0.08), radius: 5, y: 2)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("MY DISCOVERIES")
                    .font(AppTheme.Fonts.micro)
                    .tracking(2)
                    .foregroundStyle(AppTheme.Colors.vibrantCyan)
                Text("Science Wall")
                    .font(AppTheme.Fonts.headline)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
            }

            Spacer()

            // Entry count badge
            HStack(spacing: 4) {
                Image(systemName: "sparkles")
                    .font(.caption)
                    .foregroundStyle(AppTheme.Colors.vibrantLilac)
                Text("\(gameManager.journalEntries.count)")
                    .font(AppTheme.Fonts.caption2).fontWeight(.bold)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.white.opacity(0.8))
            .clipShape(Capsule())
            .shadow(color: Color.black.opacity(0.05), radius: 4)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 10)
        .opacity(headerAppeared ? 1 : 0)
        .offset(y: headerAppeared ? 0 : -10)
        .onAppear {
            withAnimation(AppTheme.Animations.bouncy.delay(0.1)) {
                headerAppeared = true
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                Circle()
                    .fill(AppTheme.Colors.vibrantCyan.opacity(0.1))
                    .frame(width: 140, height: 140)
                Circle()
                    .fill(AppTheme.Colors.vibrantLilac.opacity(0.08))
                    .frame(width: 110, height: 110)
                Image(systemName: "sparkle.magnifyingglass")
                    .font(.system(size: 52))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [AppTheme.Colors.vibrantCyan, AppTheme.Colors.vibrantLilac],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
            }

            VStack(spacing: 8) {
                Text("No discoveries yet!")
                    .font(AppTheme.Fonts.headerSmall)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                Text("Complete a journal entry to see\nyour scientific breakthroughs here.")
                    .font(AppTheme.Fonts.body)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
            }

            Text("Every great scientist starts\nwith a single observation.")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(AppTheme.Colors.vibrantLilac.opacity(0.6))
                .multilineTextAlignment(.center)
                .italic()

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 40)
    }

    // MARK: - Discovery List

    private var discoveryList: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVStack(spacing: 16) {
                ForEach(Array(gameManager.journalEntries.enumerated()), id: \.element.id) { index, entry in
                    let entryNumber = gameManager.journalEntries.count - index

                    DiscoveryCard(entry: entry, entryNumber: entryNumber)
                        .opacity(cardsAppeared ? 1 : 0)
                        .offset(y: cardsAppeared ? 0 : 20)
                        .animation(
                            AppTheme.Animations.bouncy.delay(Double(index) * 0.08),
                            value: cardsAppeared
                        )
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 40)
        }
        .onAppear {
            withAnimation { cardsAppeared = true }
        }
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - DiscoveryCard
// ═══════════════════════════════════════════════════════════════

private struct DiscoveryCard: View {
    let entry: JournalEntry
    let entryNumber: Int

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: entry.date)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // ── Top row: Date + Mood ──
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "calendar")
                        .font(.caption)
                        .foregroundStyle(AppTheme.Colors.vibrantCyan)
                    Text(formattedDate)
                        .font(AppTheme.Fonts.caption2)
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                }

                Spacer()

                Text(entry.mood)
                    .font(.system(size: 28))
                    .shadow(color: .black.opacity(0.1), radius: 2)
            }

            // ── Entry number badge ──
            HStack(spacing: 6) {
                Image(systemName: "number")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(AppTheme.Colors.vibrantLilac)
                Text("Journal Entry \(entryNumber)")
                    .font(AppTheme.Fonts.caption2)
                    .fontWeight(.bold)
                    .foregroundStyle(AppTheme.Colors.vibrantLilac)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule().fill(AppTheme.Colors.vibrantLilac.opacity(0.1))
            )

            // ── Title (if exists) ──
            if !entry.title.isEmpty {
                Text(entry.title)
                    .font(AppTheme.Fonts.headline)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
            }

            // ── Eureka moment: the discovery ──
            if !entry.resultText.isEmpty {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "lightbulb.max.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.yellow, .orange],
                                startPoint: .top, endPoint: .bottom
                            )
                        )
                        .shadow(color: .orange.opacity(0.4), radius: 4)

                    Text(entry.resultText)
                        .font(AppTheme.Fonts.body)
                        .foregroundStyle(AppTheme.Colors.textPrimary)
                        .lineSpacing(3)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.yellow.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(Color.orange.opacity(0.15), lineWidth: 1)
                        )
                )
            } else {
                HStack(spacing: 8) {
                    Image(systemName: "ellipsis.bubble")
                        .foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.5))
                    Text("No conclusion recorded yet")
                        .font(AppTheme.Fonts.caption)
                        .foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.6))
                        .italic()
                }
            }

            // ── Bottom badges ──
            HStack(spacing: 10) {
                if entry.hasDrawing {
                    badge(icon: "pencil.and.scribble", label: "Drawing", color: AppTheme.Colors.vibrantMint)
                }
                if entry.hasPhoto {
                    badge(icon: "camera.fill", label: "Photo", color: AppTheme.Colors.vibrantOrange)
                }
                Spacer()
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous)
                .fill(.ultraThinMaterial)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous)
                        .fill(AppTheme.Colors.glassCard)
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Layout.radius, style: .continuous)
                .stroke(AppTheme.Colors.glassBorder, lineWidth: 1)
        )
        .shadow(color: AppTheme.Colors.glassShadow, radius: 12, y: 6)
    }

    private func badge(icon: String, label: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 10))
            Text(label).font(AppTheme.Fonts.micro)
        }
        .foregroundStyle(color)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.1))
        .clipShape(Capsule())
    }
}
