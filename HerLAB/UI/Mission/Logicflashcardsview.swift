import SwiftUI

struct LogicFlashcardsView: View {
    let onStartGame: () -> Void

    @State private var currentPage: Int = 0
    @State private var andInputA = false
    @State private var andInputB = false
    @State private var orInputA = false
    @State private var orInputB = false
    @State private var notInput = true

    // Track if user has interacted with each demo
    @State private var andTouched = false
    @State private var orTouched = false
    @State private var notTouched = false

    private let totalPages = 5

    var body: some View {
        ZStack {
            CleanBackgroundView()

            VStack(spacing: 0) {
                // Progress dots
                HStack(spacing: 10) {
                    ForEach(0..<totalPages, id: \.self) { i in
                        Capsule()
                            .fill(i == currentPage ? AppTheme.Colors.vibrantCyan : Color.black.opacity(0.12))
                            .frame(width: i == currentPage ? 28 : 10, height: 8)
                            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: currentPage)
                    }
                }
                .padding(.top, 24)
                .padding(.bottom, 16)

                TabView(selection: $currentPage) {
                    introCard.tag(0)
                    andCard.tag(1)
                    orCard.tag(2)
                    notCard.tag(3)
                    startCard.tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentPage)
            }
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Intro Card
    // ══════════════════════════════════════════════════════════

    private var introCard: some View {
        flashcardLayout {
            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(AppTheme.Colors.vibrantCyan.opacity(0.1))
                        .frame(width: 100, height: 100)
                    Image(systemName: "cpu.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(AppTheme.Colors.vibrantCyan)
                }

                Text("Logic Gates! ⚡️")
                    .font(AppTheme.Fonts.headerLarge)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Your phone makes decisions all the time.\nHow does it know what to do?")
                    .font(AppTheme.Fonts.body)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)

                (Text("It uses tiny switches called ") +
                 Text("GATES")
                    .foregroundStyle(AppTheme.Colors.vibrantCyan)
                    .fontWeight(.bold) +
                 Text(". They only say ") +
                 Text("YES")
                    .foregroundStyle(AppTheme.Colors.vibrantCyan)
                    .fontWeight(.bold) +
                 Text(" or ") +
                 Text("NO")
                    .foregroundStyle(AppTheme.Colors.vibrantCyan)
                    .fontWeight(.bold) +
                 Text("!"))
                    .font(AppTheme.Fonts.body)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)

                // Animated swipe hint — much more visible
                SwipeHintView()
                    .padding(.top, 6)
            }
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - AND Card
    // ══════════════════════════════════════════════════════════

    private var andCard: some View {
        flashcardLayout {
            VStack(spacing: 18) {
                gateHeader(title: "AND Gate", symbol: "arrow.triangle.merge", color: AppTheme.Colors.vibrantCyan)

                (Text("") +
                 Text("BOTH")
                    .foregroundStyle(AppTheme.Colors.vibrantCyan)
                    .fontWeight(.bold) +
                 Text(" inputs must be ON for it to work."))
                    .font(AppTheme.Fonts.headline)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("🔐 Like a safe that needs a key AND a password.")
                    .font(AppTheme.Fonts.body)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center)

                interactiveDemo(
                    inputA: $andInputA,
                    inputB: $andInputB,
                    output: andInputA && andInputB,
                    color: AppTheme.Colors.vibrantCyan,
                    touched: $andTouched
                )

                truthTableView(
                    rows: [("OFF", "OFF", "OFF"), ("ON", "OFF", "OFF"), ("OFF", "ON", "OFF"), ("ON", "ON", "ON")],
                    color: AppTheme.Colors.vibrantCyan
                )
            }
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - OR Card
    // ══════════════════════════════════════════════════════════

    private var orCard: some View {
        flashcardLayout {
            VStack(spacing: 18) {
                gateHeader(title: "OR Gate", symbol: "arrow.triangle.branch", color: AppTheme.Colors.vibrantLilac)

                (Text("Just ") +
                 Text("ONE")
                    .foregroundStyle(AppTheme.Colors.vibrantLilac)
                    .fontWeight(.bold) +
                 Text(" input ON is enough!"))
                    .font(AppTheme.Fonts.headline)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("💡 Like a room with two light switches — either one turns on the light.")
                    .font(AppTheme.Fonts.body)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center)

                interactiveDemo(
                    inputA: $orInputA,
                    inputB: $orInputB,
                    output: orInputA || orInputB,
                    color: AppTheme.Colors.vibrantLilac,
                    touched: $orTouched
                )

                truthTableView(
                    rows: [("OFF", "OFF", "OFF"), ("ON", "OFF", "ON"), ("OFF", "ON", "ON"), ("ON", "ON", "ON")],
                    color: AppTheme.Colors.vibrantLilac
                )
            }
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - NOT Card
    // ══════════════════════════════════════════════════════════

    private var notCard: some View {
        flashcardLayout {
            VStack(spacing: 18) {
                gateHeader(title: "NOT Gate", symbol: "exclamationmark.triangle", color: AppTheme.Colors.vibrantPink)

                (Text("Flips the signal! ") +
                 Text("ON")
                    .foregroundStyle(AppTheme.Colors.vibrantPink)
                    .fontWeight(.bold) +
                 Text(" → ") +
                 Text("OFF")
                    .foregroundStyle(AppTheme.Colors.vibrantPink)
                    .fontWeight(.bold) +
                 Text(", and ") +
                 Text("OFF")
                    .foregroundStyle(AppTheme.Colors.vibrantPink)
                    .fontWeight(.bold) +
                 Text(" → ") +
                 Text("ON")
                    .foregroundStyle(AppTheme.Colors.vibrantPink)
                    .fontWeight(.bold) +
                 Text("."))
                    .font(AppTheme.Fonts.headline)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("🙃 The queen of doing the opposite!")
                    .font(AppTheme.Fonts.body)
                    .foregroundStyle(AppTheme.Colors.vibrantPink)
                    .multilineTextAlignment(.center)

                // NOT demo — single input
                notDemoView()

                Spacer(minLength: 4)
            }
        }
    }

    // NOT needs only one toggle, keep it separate
    private func notDemoView() -> some View {
        VStack(spacing: 10) {
            // Tap hint
            if !notTouched {
                TapHintLabel(color: AppTheme.Colors.vibrantPink)
            }

            HStack(spacing: 24) {
                VStack(spacing: 8) {
                    Text("INPUT")
                        .font(AppTheme.Fonts.caption).fontWeight(.bold)
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                    Toggle("", isOn: $notInput)
                        .labelsHidden()
                        .tint(AppTheme.Colors.vibrantPink)
                        .scaleEffect(1.1)
                        .onChange(of: notInput) { _, _ in
                            HapticManager.shared.selection()
                            notTouched = true
                        }
                }

                Image(systemName: "arrow.right")
                    .font(.title3.bold())
                    .foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.4))

                VStack(spacing: 8) {
                    Text("OUTPUT")
                        .font(AppTheme.Fonts.caption).fontWeight(.bold)
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                    Circle()
                        .fill(!notInput ? AppTheme.Colors.vibrantPink : Color.gray.opacity(0.12))
                        .frame(width: 54, height: 54)
                        .overlay(
                            Text(!notInput ? "ON" : "OFF")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundStyle(!notInput ? .white : Color.gray)
                        )
                        .shadow(color: !notInput ? AppTheme.Colors.vibrantPink.opacity(0.4) : .clear, radius: 8)
                        .animation(.spring(response: 0.3), value: notInput)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(AppTheme.Colors.vibrantPink.opacity(0.06))
            )
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Start Card
    // ══════════════════════════════════════════════════════════

    private var startCard: some View {
        flashcardLayout {
            VStack(spacing: 26) {
                ZStack {
                    Circle()
                        .fill(AppTheme.Colors.vibrantMint.opacity(0.1))
                        .frame(width: 100, height: 100)
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(AppTheme.Colors.vibrantMint)
                }

                Text("You're an Engineer now! 🎉")
                    .font(AppTheme.Fonts.headerLarge)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Drag the right gate and\npower up the circuit!")
                    .font(AppTheme.Fonts.body)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)

                PrimaryButton(title: "Let's Go!", icon: "play.fill", color: AppTheme.Colors.vibrantCyan) {
                    HapticManager.shared.playSuccess()
                    onStartGame()
                }
                .padding(.horizontal, 16)
            }
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Reusable Components
    // ══════════════════════════════════════════════════════════

    private func flashcardLayout<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ScrollView(showsIndicators: false) {
            content()
                .padding(26)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.Layout.radiusLarge, style: .continuous)
                        .fill(Color(white: 0.96))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.Layout.radiusLarge, style: .continuous)
                        .stroke(Color.white, lineWidth: 1.5)
                )
                .shadow(color: Color.black.opacity(0.08), radius: 20, y: 8)
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 20)
        }
    }

    private func gateHeader(title: String, symbol: String, color: Color) -> some View {
        VStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.system(size: 42, weight: .bold))
                .foregroundStyle(color)
                .shadow(color: color.opacity(0.25), radius: 6)
            Text(title)
                .font(AppTheme.Fonts.headerSmall)
                .foregroundStyle(AppTheme.Colors.textPrimary)
        }
    }

    private func interactiveDemo(
        inputA: Binding<Bool>,
        inputB: Binding<Bool>,
        output: Bool,
        color: Color,
        touched: Binding<Bool>
    ) -> some View {
        VStack(spacing: 10) {
            // Animated hint — disappears after first touch
            if !touched.wrappedValue {
                TapHintLabel(color: color)
            }

            HStack(spacing: 18) {
                VStack(spacing: 8) {
                    Text("A")
                        .font(AppTheme.Fonts.caption).fontWeight(.bold)
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                    Toggle("", isOn: inputA)
                        .labelsHidden()
                        .tint(color)
                        .scaleEffect(1.1)
                        .onChange(of: inputA.wrappedValue) { _, _ in
                            HapticManager.shared.selection()
                            touched.wrappedValue = true
                        }
                }
                VStack(spacing: 8) {
                    Text("B")
                        .font(AppTheme.Fonts.caption).fontWeight(.bold)
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                    Toggle("", isOn: inputB)
                        .labelsHidden()
                        .tint(color)
                        .scaleEffect(1.1)
                        .onChange(of: inputB.wrappedValue) { _, _ in
                            HapticManager.shared.selection()
                            touched.wrappedValue = true
                        }
                }

                Image(systemName: "arrow.right")
                    .font(.title3.bold())
                    .foregroundStyle(AppTheme.Colors.textSecondary.opacity(0.4))

                VStack(spacing: 8) {
                    Text("OUTPUT")
                        .font(AppTheme.Fonts.caption).fontWeight(.bold)
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                    Circle()
                        .fill(output ? color : Color.gray.opacity(0.12))
                        .frame(width: 54, height: 54)
                        .overlay(
                            Text(output ? "ON" : "OFF")
                                .font(.system(size: 13, weight: .bold, design: .rounded))
                                .foregroundStyle(output ? .white : Color.gray)
                        )
                        .shadow(color: output ? color.opacity(0.4) : .clear, radius: 8)
                        .animation(.spring(response: 0.3), value: output)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(color.opacity(0.06))
            )
        }
    }

    private func truthTableView(rows: [(String, String, String)], color: Color) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text("A").frame(maxWidth: .infinity)
                Text("B").frame(maxWidth: .infinity)
                Text("OUT").frame(maxWidth: .infinity)
            }
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .foregroundStyle(color)
            .padding(.vertical, 10)
            .background(color.opacity(0.08))

            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack {
                    Text(row.0).frame(maxWidth: .infinity).fontWeight(.semibold)
                        .foregroundStyle(AppTheme.Colors.textPrimary)
                    Text(row.1).frame(maxWidth: .infinity).fontWeight(.semibold)
                        .foregroundStyle(AppTheme.Colors.textPrimary)
                    Text(row.2).frame(maxWidth: .infinity).fontWeight(.bold)
                        .foregroundStyle(row.2 == "ON" ? color : AppTheme.Colors.textSecondary)
                }
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .padding(.vertical, 8)
                Divider().opacity(0.2)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(color.opacity(0.15), lineWidth: 1)
        )
    }
}

// ══════════════════════════════════════════════════════════
// MARK: - Tap Hint Label
// Small animated label shown until user touches a toggle
// ══════════════════════════════════════════════════════════

private struct TapHintLabel: View {
    let color: Color
    @State private var pulsing = false

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "hand.tap.fill")
                .font(.system(size: 15))
                .foregroundStyle(color)
                .scaleEffect(pulsing ? 1.25 : 1.0)
                .animation(
                    .easeInOut(duration: 0.7).repeatForever(autoreverses: true),
                    value: pulsing
                )
            Text("Tap the switches and see what happens!")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(color)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(color.opacity(0.1))
        .clipShape(Capsule())
        .onAppear { pulsing = true }
        .transition(.opacity.combined(with: .scale(scale: 0.9)))
    }
}

// ══════════════════════════════════════════════════════════
// MARK: - Swipe Hint View
// Animated swipe arrow for the intro card
// ══════════════════════════════════════════════════════════

private struct SwipeHintView: View {
    @State private var offset: CGFloat = 0
    @State private var opacity: Double = 1

    var body: some View {
        HStack(spacing: 8) {
            Text("Swipe to learn each gate")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(AppTheme.Colors.vibrantCyan)

            HStack(spacing: 2) {
                ForEach(0..<3, id: \.self) { i in
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(AppTheme.Colors.vibrantCyan.opacity(i == 0 ? 0.4 : i == 1 ? 0.7 : 1.0))
                }
            }
            .offset(x: offset)
            .opacity(opacity)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(AppTheme.Colors.vibrantCyan.opacity(0.1))
        .clipShape(Capsule())
        .onAppear {
            withAnimation(
                .easeInOut(duration: 0.9).repeatForever(autoreverses: true)
            ) {
                offset = 8
                opacity = 0.6
            }
        }
    }
}
