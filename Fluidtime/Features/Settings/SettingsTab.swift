import SwiftUI

extension AppFeature.SettingsTab {
    var title: LocalizedStringResource {
        switch self {
        case .account: .account
        case .general: .general
        case .menuBar: .menuBar
        case .shortcuts: .settingsShortcuts
        case .tracking: .tracking
        case .schedule: .settingsSchedule
        case .reminders: .settingsReminders
        case .earnings: .workspaceEarnings
        }
    }

    @MainActor var icon: SidebarIcon {
        switch self {
        case .account: .account
        case .general: SidebarIcon(symbol: "gearshape.fill", color: .gray)
        case .menuBar: SidebarIcon(symbol: "menubar.rectangle", color: .indigo)
        case .shortcuts: SidebarIcon(symbol: "command", color: .gray)
        case .tracking: SidebarIcon(symbol: "timer", color: .orange)
        case .schedule: SidebarIcon(symbol: "calendar", color: .red)
        case .reminders: SidebarIcon(symbol: "bell.fill", color: .purple)
        case .earnings: SidebarIcon(symbol: "banknote.fill", color: .green)
        }
    }

    func match(_ query: String) -> String? {
        let name = String(localized: title)
        if query.isEmpty || name.localizedStandardContains(query) { return name }
        return controls.lazy.map { String(localized: $0) }.first { $0.localizedStandardContains(query) }
    }

    private var controls: [LocalizedStringResource] {
        switch self {
        case .account: [
                .solidtimeAccount,
                .instanceAddress,
                .apiKey,
                .connect,
                .disconnect,
                .openSolidtime,
                .updateConnection
            ]
        case .general: [.themeAppearance, .themeAuto, .themeLight, .themeDark, .launchAtLogin, .updatesTitle,
                        .updatesAutomaticChecks, .updatesAutomaticInstallation, .updatesCheckNow, .updatesOpenReleases]
        case .menuBar: [.display, .runningTimer, .todaysTotal, .thisWeeksTotal, .clockOnly, .showSeconds,
                        .menuBarShowClock, .menuBarProjectColor]
        case .shortcuts: [.keyboardShortcut, .showOrHideFluidtime, .shortcutToggleTimer, .restoreDefault]
        case .tracking: [
                .organization,
                .trackTimeIn,
                .projectsVisibilityTitle,
                .projectsManage,
                .timeZone,
                .weekStartsOn
            ]
        case .schedule: [.goalsTitle, .goalsDailyHours, .goalsWeeklyHours, .goalsMonthlyHours, .calendarTitle,
                         .calendarDaysPerWeek, .lunchTitle, .lunchStart, .lunchEnd]
        case .reminders: [.reminderTitle, .feedbackShowConfirmations, .reminderIdleMinutes, .reminderLongHours]
        case .earnings: [.earningsEnabled, .earningsHourlyRate, .earningsCurrency, .earningsReveal]
        }
    }
}
