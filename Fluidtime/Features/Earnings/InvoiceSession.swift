import Foundation

struct InvoiceSession: Equatable, Sendable {
    var additions: [InvoiceAddition]
    let savedRate: EarningsSettings?
    let calendar: Calendar
    var period = AnalysisPeriod.lastMonth
    var customStart: Date
    var customEnd: Date
    var temporaryRate: Decimal?
    var rateDraft = ""
    var temporaryCurrency = EarningsSettings().currency
    var amountDraft = ""
    var nameDraft = ""

    init(additions: [InvoiceAddition], savedRate: EarningsSettings?, calendar: Calendar, now: Date) {
        self.additions = additions
        self.savedRate = savedRate
        self.calendar = calendar
        let previous = period.interval(calendar: calendar, now: now, start: now, end: now)
        customStart = previous.start
        customEnd = calendar.date(byAdding: .day, value: -1, to: previous.end) ?? previous.start
        if !Locale.commonISOCurrencyCodes.contains(temporaryCurrency) {
            temporaryCurrency = "USD"
        }
    }

    var rate: Decimal? {
        savedRate?.hourlyRate ?? temporaryRate
    }

    var currency: String {
        savedRate?.currency ?? temporaryCurrency
    }

    var hasPositiveRate: Bool {
        guard let rate else { return false }
        return !rate.isNaN && rate > 0
    }

    func trackedAmount(hours: Decimal) -> Decimal? {
        if hours == 0 {
            return 0
        }
        guard hasPositiveRate, let rate else { return nil }
        let amount = hours * rate
        return amount.isNaN ? nil : amount
    }

    func totalAmount(trackedHours: Decimal) -> Decimal? {
        guard var amount = trackedAmount(hours: trackedHours) else { return nil }
        for addition in additions where addition.currency == currency {
            amount += addition.amount
        }
        return amount.isNaN ? nil : amount
    }

    func trackedHours(_ entries: [TimeEntry], at now: Date) -> Decimal {
        let interval = period.interval(calendar: calendar, now: now, start: customStart, end: customEnd)
        return InvoiceHours.tracked(entries, in: interval, at: now)
    }
}
