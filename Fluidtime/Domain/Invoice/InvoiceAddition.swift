import Foundation

struct InvoiceAddition: Codable, Equatable, Identifiable, Sendable {
    let id: UUID
    let amount: Decimal
    let currency: String
    let name: String?

    init(id: UUID, amount: Decimal, currency: String, name: String = "") {
        self.id = id
        self.amount = amount
        self.currency = currency
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.name = trimmedName.isEmpty ? nil : trimmedName
    }
}

enum InvoiceHours {
    static func tracked(_ entries: [TimeEntry], in interval: DateInterval, at now: Date) -> Decimal {
        Decimal(TrackedTime.total(entries.filter { $0.end != nil }, in: interval, now: now)) / 3600
    }

    static func additional(_ amount: Decimal, at rate: Decimal?) -> Decimal? {
        guard let rate, rate.isPositive, amount.isPositive else { return nil }
        let hours = amount / rate
        return hours.isNaN ? nil : hours
    }

    static func total(tracked: Decimal, additions: [InvoiceAddition], currency: String, rate: Decimal?) -> Decimal? {
        var total = tracked
        for addition in additions where addition.currency == currency {
            guard let hours = additional(addition.amount, at: rate) else { return nil }
            total += hours
        }
        return total.isNaN ? nil : total
    }
}

private extension Decimal {
    var isPositive: Bool {
        !isNaN && self > 0
    }
}

enum InvoiceNumber {
    static func positive(_ input: String, locale: Locale) -> Decimal? {
        let value = input.trimmingCharacters(in: .whitespacesAndNewlines)
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .decimal
        formatter.generatesDecimalNumbers = true
        var range = NSRange(location: 0, length: value.utf16.count)
        let expected = range
        var object: AnyObject?
        try? formatter.getObjectValue(&object, for: value, range: &range)
        guard range == expected, let number = object as? NSNumber, number.decimalValue.isPositive else { return nil }
        return number.decimalValue
    }

    static let hours = Decimal.FormatStyle.number.precision(.fractionLength(0 ... 4))

    static func amount(_ currency: String) -> Decimal.FormatStyle.Currency {
        .currency(code: currency).presentation(.isoCode).precision(.fractionLength(0 ... 38))
    }
}
