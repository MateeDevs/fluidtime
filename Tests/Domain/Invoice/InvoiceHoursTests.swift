import ComposableArchitecture
@testable import FluidtimeCore
import Foundation
import Testing

struct InvoiceHoursTests {
    @Test func `additions saved without a name still decode and can store a name`() throws {
        let legacy = Data("""
        [{"id":"00000000-0000-0000-0000-000000000001","amount":790,"currency":"CZK"}]
        """.utf8)
        let unnamed = InvoiceAddition(id: UUID(1), amount: 790, currency: "CZK")
        #expect(try JSONDecoder().decode([InvoiceAddition].self, from: legacy) == [unnamed])
        let named = InvoiceAddition(id: unnamed.id, amount: 790, currency: "CZK", name: "  Expenses  ")
        #expect(named.name == "Expenses")
        let encoded = try JSONEncoder().encode(named)
        #expect(try JSONDecoder().decode(InvoiceAddition.self, from: encoded) == named)
    }

    @Test func `tracked invoice hours clip completed entries to account dates and merge overlaps`() throws {
        let calendar = try AnalyticsFixtures.calendar("Europe/Prague")
        let now = try AnalyticsFixtures.date("2026-04-03T08:00:00Z")
        let interval = AnalysisPeriod.lastMonth.interval(calendar: calendar, now: now, start: now, end: now)
        let entries = try [
            AnalyticsFixtures.entry("start", start: "2026-02-28T22:00:00Z", end: "2026-03-01T04:30:00Z"),
            AnalyticsFixtures.entry("overlap", start: "2026-03-01T03:30:00Z", end: "2026-03-01T07:30:00Z",
                                    billable: false),
            AnalyticsFixtures.entry("end", start: "2026-03-31T20:00:00Z", end: "2026-04-01T01:00:00Z"),
            AnalyticsFixtures.entry("running", start: "2026-03-31T18:00:00Z", end: nil)
        ]
        #expect(InvoiceHours.tracked(entries, in: interval, at: now) == Decimal(105) / 10)
    }

    @Test func `invoice totals sum the unrounded hours and exclude other currencies`() throws {
        let additions = [
            InvoiceAddition(id: UUID(0), amount: 1000, currency: "CZK"),
            InvoiceAddition(id: UUID(1), amount: 1000, currency: "CZK"),
            InvoiceAddition(id: UUID(2), amount: 1000, currency: "EUR")
        ]
        let format = InvoiceNumber.hours.locale(Locale(identifier: "cs_CZ"))
        let tracked = Decimal(105) / 10
        let hours = try #require(InvoiceHours.additional(1000, at: 750))
        let total = try #require(InvoiceHours.total(tracked: tracked, additions: additions, currency: "CZK", rate: 750))
        #expect(hours.formatted(format) == "1,3333")
        #expect(tracked.formatted(format) == "10,5")
        #expect(total.formatted(format) == "13,1667")
        #expect(InvoiceHours.total(tracked: tracked, additions: additions, currency: "CZK", rate: 0) == nil)
        #expect(InvoiceHours.total(tracked: tracked, additions: additions, currency: "USD", rate: nil) == tracked)
    }

    @Test func `invoice amount adds the original amounts in the selected currency to tracked work`() {
        var invoice = InvoiceSession(additions: [
            InvoiceAddition(id: UUID(0), amount: 125, currency: "CZK"),
            InvoiceAddition(id: UUID(1), amount: 75, currency: "EUR")
        ], savedRate: nil, calendar: .current, now: .now)
        invoice.temporaryCurrency = "CZK"
        #expect(invoice.totalAmount(trackedHours: 1) == nil)
        #expect(invoice.totalAmount(trackedHours: 0) == 125)
        invoice.temporaryRate = 750
        let hours = Decimal(105) / 10
        #expect(invoice.trackedAmount(hours: hours) == 7875)
        #expect(invoice.totalAmount(trackedHours: hours) == 8000)
    }

    @Test func `amount entry accepts the local decimal separator and validates the whole field`() {
        let locale = Locale(identifier: "cs_CZ")
        #expect(InvoiceNumber.positive("10,50", locale: locale) == Decimal(105) / 10)
        #expect(InvoiceNumber.positive("10,50 CZK", locale: locale) == nil)
        #expect(InvoiceNumber.positive("-1", locale: locale) == nil)
        #expect(InvoiceNumber.positive("0", locale: locale) == nil)
    }
}
