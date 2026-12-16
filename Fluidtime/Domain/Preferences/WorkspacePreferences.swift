import Foundation

struct WorkspacePreferences: Codable, Equatable, Sendable {
    var calendarWeekdaysOnly = false
    var dailyGoalHours = 8.0
    var weeklyGoalHours = 40.0
    var monthlyGoalHours: Double?
    var earningsEnabled = false
    var timerFeedback = true
    var idleReminderMinutes = 0
    var longTimerReminderHours = 0
    var presets: [TimerPreset] = []
    var lunchWindow = LunchWindow()
}

struct TimerPreset: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    let scope: String
    var description: String
    var projectId: String

    var title: String {
        description.isEmpty ? String(localized: .noDescription) : description
    }
}

extension WorkspacePreferences {
    private enum CodingKeys: String, CodingKey {
        case calendarWeekdaysOnly
        case dailyGoalHours, weeklyGoalHours, monthlyGoalHours, timerFeedback, earningsEnabled
        case idleReminderMinutes, longTimerReminderHours, presets, lunchWindow
    }

    init(from decoder: any Decoder) throws {
        self.init()
        let values = try decoder.container(keyedBy: CodingKeys.self)
        calendarWeekdaysOnly = try values.decodeIfPresent(Bool.self, forKey: .calendarWeekdaysOnly) ?? false
        dailyGoalHours = try values.decodeIfPresent(Double.self, forKey: .dailyGoalHours) ?? dailyGoalHours
        weeklyGoalHours = try values.decodeIfPresent(Double.self, forKey: .weeklyGoalHours) ?? weeklyGoalHours
        monthlyGoalHours = try values.decodeIfPresent(Double.self, forKey: .monthlyGoalHours)
        earningsEnabled = try values.decodeIfPresent(Bool.self, forKey: .earningsEnabled) ?? false
        timerFeedback = try values.decodeIfPresent(Bool.self, forKey: .timerFeedback) ?? timerFeedback
        idleReminderMinutes = try values.decodeIfPresent(Int.self, forKey: .idleReminderMinutes) ?? idleReminderMinutes
        longTimerReminderHours = try values.decodeIfPresent(Int.self, forKey: .longTimerReminderHours)
            ?? longTimerReminderHours
        presets = try values.decodeIfPresent([TimerPreset].self, forKey: .presets) ?? presets
        lunchWindow = try values.decodeIfPresent(LunchWindow.self, forKey: .lunchWindow)?.normalized ?? lunchWindow
    }
}
