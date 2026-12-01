import ComposableArchitecture
import Foundation

extension EarningsFeature {
    func unlockInvoice(useSavedRate: Bool, calendar: Calendar, state: inout State) -> Effect<Action> {
        let date = now
        return unlock(
            .invoice, state: &state,
            load: { [earnings, invoiceAdditions] scope in
                let savedRate = try useSavedRate ? earnings.load(scope) : nil
                try Task.checkCancellation()
                let additions = try await invoiceAdditions.load(scope)
                return InvoiceSession(additions: additions, savedRate: savedRate, calendar: calendar, now: date)
            },
            response: { .invoiceUnlockResponse($0, $1) }
        )
    }

    func applyInvoiceUnlock(
        _ id: UUID, result: Result<InvoiceSession?, Failure>, state: inout State
    ) -> Effect<Action> {
        guard state.operation == id, state.pendingSurface == .invoice else { return .none }
        state.pendingSurface = nil
        switch result {
        case let .success(invoice):
            state.invoice = invoice
            state.surface = invoice == nil ? nil : .invoice
        case let .failure(failure):
            state.invoiceError = failure.message
        }
        return finishOperation(&state)
    }

    func handleInvoiceAction(_ action: InvoiceAction, state: inout State) -> Effect<Action> {
        guard state.surface == .invoice, var invoice = state.invoice, state.operation == nil else { return .none }
        switch action {
        case let .edit(edit):
            updateInvoice(edit, invoice: &invoice)
            state.invoice = invoice
            if case .amountChanged = edit {
                state.invoiceError = nil
            }
            return .none
        case let .add(locale):
            return addInvoiceAmount(invoice, locale: locale, state: &state)
        case let .rename(id, name):
            return renameInvoiceAddition(id, name: name, invoice: invoice, state: &state)
        case let .remove(id):
            guard invoice.additions.contains(where: { $0.id == id }) else { return .none }
            return saveAdditions(invoice.additions.filter { $0.id != id }, clearAmount: false, state: &state)
        }
    }

    private func updateInvoice(_ edit: InvoiceEdit, invoice: inout InvoiceSession) {
        switch edit {
        case let .periodChanged(period):
            invoice.period = period
        case let .customStartChanged(date):
            invoice.customStart = date
            invoice.customEnd = max(date, invoice.customEnd)
        case let .customEndChanged(date):
            invoice.customEnd = date
            invoice.customStart = min(date, invoice.customStart)
        case let .rateChanged(text, locale):
            guard invoice.savedRate == nil else { return }
            invoice.rateDraft = text
            invoice.temporaryRate = InvoiceNumber.positive(text, locale: locale)
        case let .currencyChanged(currency):
            guard invoice.savedRate == nil, Locale.commonISOCurrencyCodes.contains(currency) else { return }
            invoice.temporaryCurrency = currency
        case let .amountChanged(text):
            invoice.amountDraft = text
        case let .nameChanged(text):
            invoice.nameDraft = text
        }
    }

    func applyInvoiceSave(
        _ id: UUID, result: Result<[InvoiceAddition], Failure>, clearAmount: Bool, state: inout State
    ) -> Effect<Action> {
        guard state.operation == id, state.surface == .invoice else { return .none }
        switch result {
        case let .success(additions):
            state.invoice?.additions = additions
            if clearAmount {
                state.invoice?.amountDraft = ""
                state.invoice?.nameDraft = ""
            }
        case .failure:
            state.invoiceError = String(localized: .invoiceSaveFailed)
        }
        return finishOperation(&state)
    }

    private func addInvoiceAmount(
        _ invoice: InvoiceSession, locale: Locale, state: inout State
    ) -> Effect<Action> {
        guard invoice.hasPositiveRate else { return .none }
        guard let amount = InvoiceNumber.positive(invoice.amountDraft, locale: locale),
              InvoiceHours.additional(amount, at: invoice.rate) != nil
        else {
            state.invoiceError = String(localized: .invoiceValidAmount)
            return .none
        }
        let addition = InvoiceAddition(id: uuid(), amount: amount, currency: invoice.currency, name: invoice.nameDraft)
        return saveAdditions(invoice.additions + [addition], clearAmount: true, state: &state)
    }

    private func renameInvoiceAddition(
        _ id: UUID, name: String, invoice: InvoiceSession, state: inout State
    ) -> Effect<Action> {
        var additions = invoice.additions
        guard let index = additions.firstIndex(where: { $0.id == id }) else { return .none }
        let old = additions[index]
        let renamed = InvoiceAddition(id: old.id, amount: old.amount, currency: old.currency, name: name)
        guard renamed != old else { return .none }
        additions[index] = renamed
        return saveAdditions(additions, clearAmount: false, state: &state)
    }

    private func saveAdditions(
        _ additions: [InvoiceAddition], clearAmount: Bool, state: inout State
    ) -> Effect<Action> {
        let id = uuid()
        let scope = state.accountScope
        state.operation = id
        state.invoiceError = nil
        return .merge(
            .run { [invoiceAdditions] send in
                do {
                    try await invoiceAdditions.save(scope, additions)
                    try Task.checkCancellation()
                    await send(.invoiceSaveResponse(id, .success(additions), clearAmount: clearAmount))
                } catch {
                    guard !Task.isCancelled else { return }
                    await send(.invoiceSaveResponse(id, .failure(Failure(error)), clearAmount: clearAmount))
                }
            }.cancellable(id: CancelID.operation),
            progress(id)
        )
    }
}
