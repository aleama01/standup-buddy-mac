import Foundation

struct DayStats: Codable, Equatable {
    var sitSeconds = 0
    var standSeconds = 0
    var stretchesDone = 0
    var routinesSkipped = 0
    var switches = 0
    var snoozes = 0
}

/// Per-day counters, persisted to UserDefaults as JSON keyed by "yyyy-MM-dd".
@MainActor
final class StatsStore: ObservableObject {
    @Published private(set) var today = DayStats()

    private var days: [String: DayStats] = [:]
    private let storageKey = "dailyStats"
    private let keepDays = 60

    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    init() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([String: DayStats].self, from: data) {
            days = decoded
        }
        today = days[Self.key(for: Date())] ?? DayStats()
    }

    func update(_ change: (inout DayStats) -> Void) {
        let key = Self.key(for: Date())
        var day = days[key] ?? DayStats()
        change(&day)
        days[key] = day
        today = day
    }

    func lastDays(_ count: Int) -> [(date: Date, stats: DayStats)] {
        let cal = Calendar.current
        return (0..<count).compactMap { offset in
            guard let date = cal.date(byAdding: .day, value: -offset, to: Date()) else { return nil }
            return (date, days[Self.key(for: date)] ?? DayStats())
        }
    }

    /// Clears every day's counters, including today's, and saves right away.
    func reset() {
        days = [:]
        today = DayStats()
        save()
    }

    func save() {
        let cutoff = Self.key(for: Calendar.current.date(byAdding: .day, value: -keepDays, to: Date()) ?? Date())
        days = days.filter { $0.key >= cutoff }
        if let data = try? JSONEncoder().encode(days) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private static func key(for date: Date) -> String {
        formatter.string(from: date)
    }
}

func formatDuration(seconds: Int) -> String {
    let minutes = seconds / 60
    if minutes < 60 { return "\(minutes)m" }
    return "\(minutes / 60)h \(minutes % 60)m"
}
