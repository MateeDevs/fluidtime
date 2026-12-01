import ComposableArchitecture
import SwiftUI

@ViewAction(for: EarningsFeature.self)
struct InvoiceControlsView: View {
    let store: StoreOf<EarningsFeature>
    let invoice: InvoiceSession
    let date: Date
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                periodAndRate
                Spacer()
                if store.showsProgress {
                    ProgressView().controlSize(.small).accessibilityLabel(.invoiceSaving)
                }
                Button { send(.conceal(.invoice)) } label: { Image(systemName: "lock") }
                    .buttonStyle(.bordered)
                    .help(.invoiceLock)
                    .accessibilityLabel(.invoiceLock)
            }
            if invoice.period == .custom {
                customDates.disabled(store.operation != nil)
            }
            if invoice.savedRate == nil {
                temporaryRate.disabled(store.operation != nil)
                Text(.invoiceTemporaryRateHelp).font(.callout).foregroundStyle(.secondary)
            } else if !invoice.hasPositiveRate {
                Text(.invoiceSavedRateMissing).font(.callout).foregroundStyle(.secondary)
            }
        }
    }

    private var periodAndRate: some View {
        AdaptiveControlRow {
            periodPicker.disabled(store.operation != nil)
            if let rate = invoice.savedRate, invoice.hasPositiveRate {
                HStack(spacing: 6) {
                    Text(.earningsHourlyRate).foregroundStyle(.secondary)
                    Text(rate.hourlyRate, format: InvoiceNumber.amount(rate.currency).locale(locale))
                        .monospacedDigit()
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private var periodPicker: some View {
        Picker(.analyticsPeriod, selection: Binding(
            get: { invoice.period }, set: { send(.invoice(.edit(.periodChanged($0)))) }
        )) {
            ForEach([AnalysisPeriod.lastMonth, .month, .custom], id: \.self) { Text($0.title).tag($0) }
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private var customDates: some View {
        AdaptiveControlRow {
            DatePicker(.analyticsFrom, selection: Binding(
                get: { invoice.customStart }, set: { send(.invoice(.edit(.customStartChanged($0)))) }
            ), in: ...date, displayedComponents: .date)
            DatePicker(.analyticsThrough, selection: Binding(
                get: { invoice.customEnd }, set: { send(.invoice(.edit(.customEndChanged($0)))) }
            ), in: ...date, displayedComponents: .date)
        }
        .environment(\.calendar, invoice.calendar)
        .environment(\.timeZone, invoice.calendar.timeZone)
    }

    private var temporaryRate: some View {
        AdaptiveControlRow {
            TextField(String(localized: .earningsHourlyRate), text: Binding(
                get: { invoice.rateDraft }, set: { send(.invoice(.edit(.rateChanged($0, locale)))) }
            ))
            .textFieldStyle(.roundedBorder)
            .frame(width: 150)
            Picker(.earningsCurrency, selection: Binding(
                get: { invoice.currency }, set: { send(.invoice(.edit(.currencyChanged($0)))) }
            )) {
                ForEach(Locale.commonISOCurrencyCodes, id: \.self) { currency in
                    Text(locale.localizedString(forCurrencyCode: currency) ?? currency).tag(currency)
                }
            }
        }
    }
}
