import ComposableArchitecture
import SwiftUI

@ViewAction(for: EarningsFeature.self)
struct InvoiceView: View {
    let store: StoreOf<EarningsFeature>
    let data: SessionData
    let unlock: () -> Void

    private var cannotUnlock: Bool {
        data.lastSynced == nil || store.accountScope.isEmpty || store.operation != nil
    }

    var body: some View {
        Group {
            if store.surface == .invoice, let invoice = store.invoice {
                InvoiceDetailsView(store: store, invoice: invoice, entries: data.entries)
            } else {
                ContentUnavailableView {
                    VStack(spacing: 12) {
                        Button(action: unlock) {
                            Image(systemName: BiometricSymbol.name).font(.system(size: 40))
                                .padding(4).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain).foregroundStyle(.tint)
                        .accessibilityLabel(.invoiceUnlock).help(.invoiceUnlock)
                        .disabled(cannotUnlock)
                        Text(.invoiceLocked).font(.title2.bold())
                    }
                } description: {
                    Text(.invoicePrivacyHelp)
                } actions: {
                    Button(.invoiceUnlock, action: unlock)
                        .disabled(cannotUnlock)
                    if store.pendingSurface == .invoice, store.showsProgress {
                        ProgressView().controlSize(.small).accessibilityLabel(.earningsUnlocking)
                    }
                    if let error = store.invoiceError {
                        Text(error).font(.callout).foregroundStyle(.secondary)
                    } else if data.lastSynced == nil {
                        Text(.analyticsUnavailable).font(.callout).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .onDisappear { send(.conceal(.invoice)) }
    }
}

@ViewAction(for: EarningsFeature.self)
private struct InvoiceDetailsView: View {
    let store: StoreOf<EarningsFeature>
    let invoice: InvoiceSession
    let entries: [TimeEntry]
    @Environment(\.locale) private var locale

    var body: some View {
        TimelineView(.everyMinute) { _ in
            let now = Date.now
            let tracked = invoice.trackedHours(entries, at: now)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    InvoiceControlsView(store: store, invoice: invoice, date: now)
                    GroupBox {
                        VStack(alignment: .leading, spacing: 12) {
                            InvoiceLedgerView(store: store, invoice: invoice, tracked: tracked)
                            Divider()
                            addControls
                            if let error = store.invoiceError {
                                Label(error, systemImage: "exclamationmark.triangle")
                                    .font(.callout).foregroundStyle(.secondary)
                            }
                        }
                        .padding(8)
                    }
                    total(tracked: tracked)
                }
                .frame(maxWidth: 820)
                .padding(20)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var addControls: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                nameField
                amountControls
            }
            VStack(alignment: .leading, spacing: 8) {
                nameField
                amountControls
            }
        }
        .textFieldStyle(.roundedBorder)
        .disabled(!invoice.hasPositiveRate || store.operation != nil)
    }

    private var nameField: some View {
        TextField(String(localized: .invoiceOptionalName), text: Binding(
            get: { invoice.nameDraft },
            set: { send(.invoice(.edit(.nameChanged($0)))) }
        ))
        .frame(minWidth: 140)
    }

    private var amountControls: some View {
        HStack(spacing: 8) {
            TextField(String(localized: .invoiceAmountColumn), text: Binding(
                get: { invoice.amountDraft },
                set: { send(.invoice(.edit(.amountChanged($0)))) }
            ))
            .frame(width: 105)
            .onSubmit(addAmount)
            Text(invoice.currency).foregroundStyle(.secondary)
            Button(.invoiceAdd, action: addAmount)
                .buttonStyle(.borderedProminent)
                .disabled(invoice.amountDraft.isEmpty)
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private func addAmount() {
        guard !invoice.amountDraft.isEmpty else { return }
        send(.invoice(.add(locale)))
    }

    private func total(tracked: Decimal) -> some View {
        let total = InvoiceHours.total(
            tracked: tracked, additions: invoice.additions, currency: invoice.currency, rate: invoice.rate
        )
        return VStack(spacing: 8) {
            HStack {
                Text(.invoiceTotalHours)
                Spacer(minLength: 12)
                if let total {
                    Text(total, format: InvoiceNumber.hours.locale(locale))
                        .help(.invoiceTotalHelp)
                } else {
                    Text(.invoiceHoursUnavailable).foregroundStyle(.secondary)
                }
            }
            .accessibilityElement(children: .combine)
            HStack {
                Text(.invoiceTotalAmount)
                Spacer(minLength: 12)
                if let amount = invoice.totalAmount(trackedHours: tracked) {
                    Text(amount, format: .currency(code: invoice.currency).presentation(.isoCode))
                } else {
                    Text(.invoiceAmountUnavailable).foregroundStyle(.secondary)
                }
            }
            .accessibilityElement(children: .combine)
        }
        .font(.headline.monospacedDigit())
        .textSelection(.enabled)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.accentColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 10))
    }
}
