import Foundation

struct Alarm: Identifiable, Codable, Equatable {
    let id: UUID
    var hour: Int
    var minute: Int
    var isEnabled: Bool
    var label: String
    var repeatDays: Set<Weekday>
    var difficulty: Difficulty
    
    var timeString: String {
        String(format: "%02d:%02d", hour, minute)
    }
    
    var nextFireDate: Date? {
        let calendar = Calendar.current
        let now = Date()
        var components = calendar.dateComponents([.year, .month, .day], from: now)
        components.hour = hour
        components.minute = minute
        components.second = 0
        
        guard let candidate = calendar.date(from: components) else { return nil }
        
        if repeatDays.isEmpty {
            return candidate > now ? candidate : calendar.date(byAdding: .day, value: 1, to: candidate)
        }
        
        for dayOffset in 0..<8 {
            guard let checkDate = calendar.date(byAdding: .day, value: dayOffset, to: candidate) else { continue }
            let weekday = calendar.component(.weekday, from: checkDate)
            if let wd = Weekday(rawValue: weekday), repeatDays.contains(wd) {
                if checkDate > now { return checkDate }
            }
        }
        return candidate
    }
    
    var repeatDescription: String {
        if repeatDays.isEmpty { return "Once" }
        if repeatDays.count == 7 { return "Every day" }
        if repeatDays == [.monday, .tuesday, .wednesday, .thursday, .friday] { return "Weekdays" }
        if repeatDays == [.saturday, .sunday] { return "Weekends" }
        return repeatDays.sorted(by: { $0.rawValue < $1.rawValue })
            .map { $0.shortName }
            .joined(separator: ", ")
    }
    
    init(
        id: UUID = UUID(),
        hour: Int = 7,
        minute: Int = 0,
        isEnabled: Bool = true,
        label: String = "Alarm",
        repeatDays: Set<Weekday> = [],
        difficulty: Difficulty = .medium
    ) {
        self.id = id
        self.hour = hour
        self.minute = minute
        self.isEnabled = isEnabled
        self.label = label
        self.repeatDays = repeatDays
        self.difficulty = difficulty
    }
}

enum Weekday: Int, Codable, Hashable, CaseIterable {
    case sunday = 1, monday, tuesday, wednesday, thursday, friday, saturday
    
    var shortName: String {
        switch self {
        case .sunday: return "Sun"
        case .monday: return "Mon"
        case .tuesday: return "Tue"
        case .wednesday: return "Wed"
        case .thursday: return "Thu"
        case .friday: return "Fri"
        case .saturday: return "Sat"
        }
    }
    
    var initial: String {
        String(shortName.prefix(1))
    }
}

enum Difficulty: String, Codable, CaseIterable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    
    var pairsCount: Int {
        switch self {
        case .easy: return 3
        case .medium: return 4
        case .hard: return 5
        }
    }
    
    var numberRange: ClosedRange<Int> {
        switch self {
        case .easy: return 1...10
        case .medium: return 5...25
        case .hard: return 10...99
        }
    }
    
    var emoji: String {
        switch self {
        case .easy: return "🟢"
        case .medium: return "🟡"
        case .hard: return "🔴"
        }
    }
    
    /// Color name string (for use with Color extension)
    var colorName: String {
        switch self {
        case .easy: return "green"
        case .medium: return "yellow"
        case .hard: return "red"
        }
    }
    
    /// Base round timer durations in seconds for each round (1, 2, 3).
    /// Easy: 120s → 90s → 60s.  Each higher difficulty reduces by 30%.
    func roundDuration(forRound round: Int) -> TimeInterval {
        let easyDurations: [TimeInterval] = [120, 90, 60] // 2:00, 1:30, 1:00
        let roundIndex = max(0, min(round - 1, 2))
        let base = easyDurations[roundIndex]
        
        switch self {
        case .easy:
            return base
        case .medium:
            return (base * 0.70).rounded() // −30%
        case .hard:
            return (base * 0.70 * 0.70).rounded() // −30% twice
        }
    }
}
