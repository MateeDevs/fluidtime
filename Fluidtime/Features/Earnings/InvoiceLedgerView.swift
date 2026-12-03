import ComposableArchitecture
import SwiftUI

@ViewAction(for: EarningsFeature.self)
struct InvoiceLedgerView: View {
    let store: StoreOf<EarningsFeature>
    let invoice: InvoiceSession
    let tracked: Decimal
    @Environment(\.locale) private var locale
    @State private var removal: InvoiceAddition?
    @State private var renameID: UUID?
    @State private var renameDraft = ""

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 10) {
            GridRow {
                Text(.invoiceEntryColumn)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(.invoiceAmountColumn).gridColumnAlignment(.trailing)
                Text(.analyticsHours).gridColumnAlignment(.trailing)
                Color.clear.frame(width: 0, height: 0)
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(.secondary)
            .accessibilityHidden(true)
            rowDivider
            GridRow {
                Label(.invoiceTrackedTime, systemImage: "clock")
                if let amount = invoice.trackedAmount(hours: tracked) {
                    Text(amount, format: .currency(code: invoice.currency).presentation(.isoCode))
                        .monospacedDigit()
                } else {
                    Text(.invoiceAmountUnavailable).foregroundStyle(.secondary)
                }
                hours(tracked)
            }
            ForEach(invoice.additions) { addition in
                rowDivider
                additionRow(addition)
            }
        }
        .confirmationDialog(.invoiceRemoveTitle, isPresented: isConfirmingRemoval, presenting: removal) { addition in
            Button(.invoiceRemove, role: .destructive) { send(.invoice(.remove(addition.id))) }
            Button(.cancel, role: .cancel) {}
        } message: { addition in
            Text(.invoiceRemoveMessage(addition.name ?? formattedAmount(addition)))
        }
        .alert(String(localized: .invoiceRename), isPresented: isRenaming, presenting: renameID) { id in
            TextField(String(localized: .invoiceOptionalName), text: $renameDraft)
            Button(.invoiceSaveName) { send(.invoice(.rename(id, renameDraft))) }
            Button(.cancel, role: .cancel) {}
        }
    }

    private var rowDivider: some View {
        Divider().gridCellUnsizedAxes(.horizontal)
    }

    private var isConfirmingRemoval: Binding<Bool> {
        Binding(get: { removal != nil }, set: {
            if !$0 {
                removal = nil
            }
        })
    }

    private var isRenaming: Binding<Bool> {
        Binding(get: { renameID != nil }, set: {
            if !$0 {
                renameID = nil
            }
        })
    }

    private func additionRow(_ addition: InvoiceAddition) -> some View {
        let amount = formattedAmount(addition)
        let value = addition.currency == invoice.currency ? InvoiceHours.additional(addition.amount, at: invoice.rate)
            : nil
        return GridRow(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 3) {
                Text(addition.name ?? String(localized: .invoiceAmount))
                if value == nil {
                    Text(addition.currency == invoice.currency ? .invoiceHoursUnavailable : .invoiceExcludedCurrency)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Text(amount)
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .accessibilityLabel(.invoiceAmountColumn)
                .accessibilityValue(Text(amount))
            if let value {
                hours(value)
            } else {
                Color.clear.frame(width: 0, height: 0)
            }
            actions(for: addition, amount: amount)
        }
    }

    private func actions(for addition: InvoiceAddition, amount: String) -> some View {
        Menu {
            Button(.invoiceRename) {
                renameDraft = addition.name ?? ""
                renameID = addition.id
            }
            Button(.invoiceRemove, role: .destructive) { removal = addition }
        } label: {
            Image(systemName: "ellipsis.circle")
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .help(.invoiceEntryActions)
        .accessibilityLabel(.invoiceActionsForEntry(addition.name ?? amount))
        .disabled(store.operation != nil)
    }

    private func formattedAmount(_ addition: InvoiceAddition) -> String {
        addition.amount.formatted(InvoiceNumber.amount(addition.currency).locale(locale))
    }

    private func hours(_ value: Decimal) -> some View {
        let formatted = value.formatted(InvoiceNumber.hours.locale(locale))
        return Text(formatted)
            .monospacedDigit()
            .accessibilityLabel(.analyticsHours)
            .accessibilityValue(Text(formatted))
    }
}
