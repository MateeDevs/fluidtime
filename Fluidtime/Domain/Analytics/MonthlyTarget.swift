import Foundation

struct MonthlyTarget {
    let hours: Double
    let weekdaysLeft: Int
    let remaining: TimeInterval

    var perWeekday: TimeInterval? {
        guard weekdaysLeft > 0 else { return nil }
        return ceil(remaining / Double(weekdaysLeft) / 60) * 60
    }

    init(preferences: WorkspacePreferences, tracked: TimeInterval, now: Date, calendar: Calendar) {
        let today = calendar.startOfDay(for: now)
        let monthEnd = calendar.dateInterval(of: .month, for: today)?.end ?? today
        var day = today
        var left = 0
        while day < monthEnd {
            if !calendar.isDateInWeekend(day) {
                left += 1
            }
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        let weeklyHours = preferences.weeklyGoalHours > 0 ? preferences.weeklyGoalHours : preferences.dailyGoalHours * 5
        hours = preferences.monthlyGoalHours ?? weeklyHours * 4
        weekdaysLeft = left
        remaining = max(0, hours * 3600 - tracked)
    }
}
