@testable import FluidtimeCore
import Foundation
import Testing

@MainActor
struct TimePickerSelectionTests {
    @Test func `minute selection stays in the second occurrence of a repeated hour`() throws {
        let calendar = try AnalyticsFixtures.calendar("Europe/Prague")
        let selection = try AnalyticsFixtures.date("2026-10-25T01:15:00Z")
        let expected = try AnalyticsFixtures.date("2026-10-25T01:37:00Z")
        let result = TimeEntryField.date(from: "2:37", on: selection,
                                         calendar: calendar, range: .distantPast ... .distantFuture)
        #expect(result == expected)
    }

    @Test func `compact input accepts exact minutes and respects the lunch limit`() throws {
        let calendar = try AnalyticsFixtures.calendar()
        let start = try AnalyticsFixtures.date("2026-12-03T11:25:00Z")
        let end = try AnalyticsFixtures.date("2026-12-03T15:00:00Z")
        let result = TimeEntryField.date(from: "1125", on: end,
                                         calendar: calendar, range: start ... end)
        #expect(result == start)
        let outside = TimeEntryField.date(from: "11:20", on: start,
                                          calendar: calendar, range: start ... end)
        #expect(outside == nil)
    }
}
