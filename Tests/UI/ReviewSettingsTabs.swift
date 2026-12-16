@testable import FluidtimeCore
import Foundation
import Testing

struct SettingsSearchTests {
    @Test func `localized control names find their pages`() {
        for page in AppFeature.SettingsTab.allCases {
            #expect(page.match("") == String(localized: page.title))
            #expect(page.match(String(localized: page.title)) == String(localized: page.title))
        }
        #expect(AppFeature.SettingsTab.schedule
            .match(String(localized: .calendarDaysPerWeek)) == String(localized: .calendarDaysPerWeek))
        #expect(AppFeature.SettingsTab.reminders
            .match(String(localized: .reminderIdleMinutes)) == String(localized: .reminderIdleMinutes))
        #expect(AppFeature.SettingsTab.shortcuts
            .match(String(localized: .shortcutToggleTimer)) == String(localized: .shortcutToggleTimer))
        #expect(AppFeature.SettingsTab.menuBar.match(String(localized: .shortcutToggleTimer)) == nil)
    }
}
