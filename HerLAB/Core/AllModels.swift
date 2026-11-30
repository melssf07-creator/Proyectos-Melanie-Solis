import SwiftUI
import Combine

// ═══════════════════════════════════════════════════════════════
// MARK: - Data Models
// ═══════════════════════════════════════════════════════════════

struct LabProgress: Codable, Equatable {
    var completed: Int
    var total: Int
    var stars: Int
    var isLocked: Bool

    var fraction: Double {
        guard total > 0 else { return 0 }
        return min(Double(completed) / Double(total), 1.0)
    }
    var isCompleted: Bool { completed >= total }
}

struct LabModule: Identifiable, Equatable, Hashable {
    let id: String
    let title: String
    let icon: String
    let color: Color
    let description: String

    static func == (lhs: LabModule, rhs: LabModule) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct JournalEntry: Identifiable, Codable {
    let id: UUID
    let date: Date
    var title: String
    var discoveryText: String
    var resultText: String
    var mood: String
    var hasDrawing: Bool
    var hasPhoto: Bool

    init(
        id: UUID = UUID(), date: Date = Date(),
        title: String = "", discoveryText: String = "",
        resultText: String = "", mood: String = "🤔",
        hasDrawing: Bool = false, hasPhoto: Bool = false
    ) {
        self.id = id; self.date = date; self.title = title
        self.discoveryText = discoveryText; self.resultText = resultText
        self.mood = mood; self.hasDrawing = hasDrawing; self.hasPhoto = hasPhoto
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - Lab Catalog (9 Missions)
// ═══════════════════════════════════════════════════════════════

enum LabCatalog {
    static let modules: [LabModule] = [
        LabModule(id: "programacion", title: "Space Signal", icon: "antenna.radiowaves.left.and.right", color: AppTheme.Colors.vibrantPink, description: "Decode a message from a distant star"),
        LabModule(id: "circuitos", title: "Logic Gates", icon: "bolt.fill", color: AppTheme.Colors.vibrantLilac, description: "Discover the world of digital logic"),
        LabModule(id: "robotica", title: "Robotics", icon: "gearshape.2.fill", color: AppTheme.Colors.vibrantMint, description: "Build smart machines"),
        LabModule(id: "codigo", title: "Code Lab", icon: "chevron.left.forwardslash.chevron.right", color: AppTheme.Colors.vibrantLilac, description: "Write your first real program"),
        LabModule(id: "espacio", title: "Space", icon: "sparkles", color: AppTheme.Colors.vibrantBlue, description: "Explore the universe and the stars"),
        LabModule(id: "binario", title: "Binary Explorer", icon: "01.square.fill", color: AppTheme.Colors.vibrantCyan, description: "Decode the language computers speak"),
        LabModule(id: "sensores", title: "Sensors Lab", icon: "sensor.fill", color: AppTheme.Colors.vibrantPink, description: "See how devices sense the world"),
        LabModule(id: "senal", title: "Signal Decoder", icon: "waveform.path.ecg", color: AppTheme.Colors.vibrantLilac, description: "Crack coded messages with math"),
        LabModule(id: "lanzamiento", title: "Final Launch", icon: "rocket.fill", color: AppTheme.Colors.vibrantMint, description: "Launch your mission into orbit")
    ]
}

// ═══════════════════════════════════════════════════════════════
// MARK: - GamificationManager
// ═══════════════════════════════════════════════════════════════
//
// LEVELING SYSTEM (STRICT):
// • 850 XP per level, flat, no scaling
// • Level = floor(totalXP / 850) + 1
// • XP towards next = totalXP % 850
// • Fraction = (totalXP % 850) / 850.0
//
// BINARY COMPLETION:
// • total = 1 for all missions
// • completeLesson → completed = 1, stars = 3 (instant 100%)
// • Cascade unlock: mission N done → mission N+1 available

class GamificationManager: ObservableObject {

    // ── XP per level (flat) ──
    static let xpPerLevel: Double = 950

    // ── Profile ──
    @AppStorage("userName")      var userName: String = "Explorer"
    @AppStorage("userAvatar")    var userAvatar: String = "👩‍🔬"
    @AppStorage("isAvatarEmoji") var isAvatarEmoji: Bool = true

    // ── XP: single source of truth ──
    @AppStorage("totalXP") var totalXP: Double = 0

    // ── Streak ──
    @AppStorage("userStreak") var streakDays: Int = 0
    @AppStorage("lastLogin")  private var lastLoginDateString: String = ""

    // ── Stats ──
    @AppStorage("totalExperiments") var totalExperiments: Int = 0
    @AppStorage("totalStars")       var totalStars: Int = 0

    // ── Onboarding ──
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false

    // ── Lab progress ──
    @Published var labProgress: [String: LabProgress] = [:] {
        didSet { saveLabProgress() }
    }

    @Published var journalEntries: [JournalEntry] = [] {
        didSet { saveJournalEntries() }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Computed Properties (STRICT 850 XP MATH)
    // ══════════════════════════════════════════════════════════

    /// Current level: starts at 1, increases every 850 XP
    var level: Int {
        Int(totalXP / Self.xpPerLevel) + 1
    }

    /// XP accumulated towards the CURRENT level (0–849)
    var currentXP: Double {
        totalXP.truncatingRemainder(dividingBy: Self.xpPerLevel)
    }

    /// XP needed to complete current level (always 850)
    var xpToNextLevel: Double {
        Self.xpPerLevel
    }

    /// Fraction for progress ring/bar: 0.0 to 1.0
    var xpFraction: Double {
        currentXP / Self.xpPerLevel
    }

    func getLevelTitle() -> String {
        switch level {
        case 1...2:  return "Curious Beginner 🌱"
        case 3...5:  return "Bold Explorer 🔍"
        case 6...9:  return "Brilliant Scientist ⚡"
        case 10...14: return "Expert Inventor 🚀"
        default:     return "Legendary Master 👑"
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Init
    // ══════════════════════════════════════════════════════════

    init() {
        loadLabProgress()
        loadJournalEntries()
        checkDailyStreak()
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - XP
    // ══════════════════════════════════════════════════════════

    /// Add XP. Triggers objectWillChange for UI reactivity.
    func addXP(_ amount: Double) {
        let oldLevel = level
        withAnimation(AppTheme.Animations.bouncy) {
            objectWillChange.send()
            totalXP += amount
        }
        if level > oldLevel {
            HapticManager.shared.playLevelUp()
        } else {
            HapticManager.shared.playSuccess()
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Binary Completion
    // ══════════════════════════════════════════════════════════

    func completeLesson(labID: String) {
        guard var prog = labProgress[labID], !prog.isLocked else { return }

        if !prog.isCompleted {
            prog.completed = prog.total
            prog.stars = 3
            labProgress[labID] = prog

            addXP(100)
            totalStars += 3
            unlockNextLab(after: labID)
        }
    }

    /// Complete with prestige bonus (+500 XP extra)
    func completeLessonWithBonus(labID: String) {
        guard var prog = labProgress[labID], !prog.isLocked else { return }

        if !prog.isCompleted {
            prog.completed = prog.total
            prog.stars = 3
            labProgress[labID] = prog

            addXP(600) // 100 base + 500 prestige
            totalStars += 3
            unlockNextLab(after: labID)
        }
    }

    private func unlockNextLab(after labID: String) {
        let modules = LabCatalog.modules
        guard let currentIndex = modules.firstIndex(where: { $0.id == labID }),
              currentIndex + 1 < modules.count else { return }

        let nextID = modules[currentIndex + 1].id
        if var nextProg = labProgress[nextID], nextProg.isLocked {
            nextProg.isLocked = false
            labProgress[nextID] = nextProg
            HapticManager.shared.playUnlock()
        }
    }

    func progress(for labID: String) -> LabProgress {
        labProgress[labID] ?? LabProgress(completed: 0, total: 1, stars: 0, isLocked: true)
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Journal
    // ══════════════════════════════════════════════════════════

    func addJournalEntry(_ entry: JournalEntry) {
        journalEntries.insert(entry, at: 0)
        totalExperiments += 1
        addXP(75)
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Profile
    // ══════════════════════════════════════════════════════════

    func updateProfile(name: String, avatar: String, isEmoji: Bool) {
        userName = name.isEmpty ? "Explorer" : name
        userAvatar = avatar
        isAvatarEmoji = isEmoji
        objectWillChange.send()
        HapticManager.shared.playSuccess()
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Streak
    // ══════════════════════════════════════════════════════════

    func checkDailyStreak() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let todayString = formatter.string(from: Date())

        guard !lastLoginDateString.isEmpty else {
            lastLoginDateString = todayString; streakDays = 1; return
        }
        guard lastLoginDateString != todayString else { return }

        if let lastDate = formatter.date(from: lastLoginDateString) {
            let diff = Calendar.current.dateComponents([.day], from: lastDate, to: Date()).day ?? 0
            streakDays = (diff == 1) ? streakDays + 1 : 1
        }
        lastLoginDateString = todayString
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Persistence
    // ══════════════════════════════════════════════════════════

    private func saveLabProgress() {
        if let data = try? JSONEncoder().encode(labProgress) {
            UserDefaults.standard.set(data, forKey: "labProgressData")
        }
    }

    private func loadLabProgress() {
        if let data = UserDefaults.standard.data(forKey: "labProgressData"),
           let decoded = try? JSONDecoder().decode([String: LabProgress].self, from: data) {
            var merged = decoded
            for (index, module) in LabCatalog.modules.enumerated() {
                if merged[module.id] == nil {
                    merged[module.id] = LabProgress(completed: 0, total: 1, stars: 0, isLocked: index != 0)
                } else if var existing = merged[module.id] {
                    if existing.total != 1 {
                        if existing.isCompleted {
                            existing.completed = 1; existing.total = 1; existing.stars = 3
                        } else {
                            existing.completed = 0; existing.total = 1
                        }
                        merged[module.id] = existing
                    }
                }
            }
            self.labProgress = merged
        } else {
            self.labProgress = defaultLabProgress()
        }
    }

    private func defaultLabProgress() -> [String: LabProgress] {
        var progress: [String: LabProgress] = [:]
        for (index, module) in LabCatalog.modules.enumerated() {
            progress[module.id] = LabProgress(completed: 0, total: 1, stars: 0, isLocked: index != 0)
        }
        return progress
    }

    private func saveJournalEntries() {
        if let data = try? JSONEncoder().encode(journalEntries) {
            UserDefaults.standard.set(data, forKey: "journalEntriesData")
        }
    }

    private func loadJournalEntries() {
        if let data = UserDefaults.standard.data(forKey: "journalEntriesData"),
           let decoded = try? JSONDecoder().decode([JournalEntry].self, from: data) {
            self.journalEntries = decoded
        }
    }

    // ══════════════════════════════════════════════════════════
    // MARK: - Reset (Demo mode)
    // ══════════════════════════════════════════════════════════

    func resetAll() {
        totalXP = 0
        streakDays = 0; totalExperiments = 0; totalStars = 0
        labProgress = defaultLabProgress(); journalEntries = []
        userName = "Explorer"; userAvatar = "👩‍🔬"; isAvatarEmoji = true
        lastLoginDateString = ""
        hasCompletedOnboarding = false
        objectWillChange.send()
    }
}
