import ComposableArchitecture
@testable import FluidtimeCore
import Foundation
import Testing

@MainActor
struct InvoiceFeatureTests {
    private let scope = "test-invoice"
    private let now = Date(timeIntervalSince1970: 1_775_440_000)
    private let calendar = Calendar(identifier: .gregorian)
    private let locale = Locale(identifier: "cs_CZ")

    @Test func `temporary rate unlocks without accessing saved earnings and is discarded on lock`() async {
        let date = now
        let invoice = InvoiceSession(additions: [], savedRate: nil, calendar: calendar, now: date)
        let store = TestStore(initialState: EarningsFeature.State(accountScope: scope)) { EarningsFeature() }
            withDependencies: {
                $0.date.now = date
                $0.uuid = .incrementing
                $0.continuousClock = TestClock()
                $0.biometrics.authenticate = { true }
                $0.invoiceAdditions.load = { _ in [] }
            }

        await unlock(store, invoice: invoice, id: UUID(0))
        await store.send(.view(.invoice(.edit(.rateChanged("750,50", locale))))) {
            $0.invoice?.rateDraft = "750,50"
            $0.invoice?.temporaryRate = Decimal(7505) / 10
        }
        await store.send(.view(.invoice(.edit(.periodChanged(.month))))) { $0.invoice?.period = .month }
        await store.send(.interface(.lock)) { $0 = EarningsFeature.State(accountScope: scope) }
        await unlock(store, invoice: invoice, id: UUID(1))
        await store.finish()
    }

    @Test(arguments: [true, false])
    func `denied or cancelled invoice unlock never reads private storage`(_ denied: Bool) async {
        let failure = Failure(AppError.message("Denied"))
        let date = now
        let store = TestStore(initialState: EarningsFeature.State(accountScope: scope)) { EarningsFeature() }
            withDependencies: {
                $0.date.now = date
                $0.uuid = .constant(UUID(0))
                $0.continuousClock = TestClock()
                $0.biometrics.authenticate = {
                    if denied {
                        throw failure
                    }
                    return false
                }
            }
        await store.send(.interface(.unlockInvoice(useSavedRate: true, calendar: calendar))) {
            $0.pendingSurface = .invoice
            $0.operation = UUID(0)
        }
        await store.receive(.invoiceUnlockResponse(UUID(0), denied ? .failure(failure) : .success(nil))) {
            $0.pendingSurface = nil
            $0.operation = nil
            $0.invoiceError = denied ? failure.message : nil
        }
        await store.finish()
    }

    @Test func `account changes discard pending invoice access and reject late results`() async {
        let id = UUID(0)
        let initial = EarningsFeature.State(accountScope: scope, pendingSurface: .invoice, operation: id)
        let invoice = InvoiceSession(additions: [], savedRate: nil, calendar: calendar, now: now)
        let store = TestStore(initialState: initial) { EarningsFeature() }
        await store.send(.interface(.contextChanged("other"))) {
            $0 = EarningsFeature.State(accountScope: "other")
        }
        await store.send(.invoiceUnlockResponse(id, .success(invoice)))
        await store.send(.invoiceSaveResponse(id, .success([]), clearAmount: true))
        await store.finish()
    }

    @Test func `added amounts reload for the same scope and a failed removal preserves the saved list`() async {
        let storage = LockIsolated<[String: [InvoiceAddition]]>([:])
        let rejectWrite = LockIsolated(false)
        let savedRate = EarningsSettings(currency: "CZK", hourlyRate: 750)
        let initial = InvoiceSession(additions: [], savedRate: savedRate, calendar: calendar, now: now)
        let date = now
        let failure = Failure(AppError.message("Save failed"))
        let store = TestStore(initialState: EarningsFeature.State(accountScope: scope)) { EarningsFeature() }
            withDependencies: {
                $0.date.now = date
                $0.uuid = .incrementing
                $0.continuousClock = TestClock()
                $0.biometrics.authenticate = { true }
                $0.earnings.load = { _ in savedRate }
                $0.invoiceAdditions.load = { storage.value[$0] ?? [] }
                $0.invoiceAdditions.save = { scope, additions in
                    if rejectWrite.value {
                        throw failure
                    }
                    storage.withValue { $0[scope] = additions }
                }
            }
        await unlock(store, invoice: initial, id: UUID(0))
        let addition = InvoiceAddition(id: UUID(1), amount: 1000, currency: "CZK", name: "Expenses")
        await store.send(.view(.invoice(.edit(.nameChanged("Expenses"))))) { $0.invoice?.nameDraft = "Expenses" }
        await store.send(.view(.invoice(.edit(.amountChanged("1000"))))) { $0.invoice?.amountDraft = "1000" }
        await store.send(.view(.invoice(.add(locale)))) { $0.operation = UUID(2) }
        await store.receive(.invoiceSaveResponse(UUID(2), .success([addition]), clearAmount: true)) {
            $0.operation = nil
            $0.invoice?.additions = [addition]
            $0.invoice?.amountDraft = ""
            $0.invoice?.nameDraft = ""
        }

        await store.send(.interface(.lock)) { $0 = EarningsFeature.State(accountScope: scope) }
        var restored = initial
        restored.additions = [addition]
        await unlock(store, invoice: restored, id: UUID(3))
        await store.send(.view(.invoice(.edit(.amountChanged("200"))))) { $0.invoice?.amountDraft = "200" }
        await verifyRemoval(store, addition: addition, rejectWrite: rejectWrite, failure: failure)
        #expect(storage.value == [scope: []])
        await store.finish()
    }

    @Test func `renaming an existing addition preserves its amount and currency`() async {
        let original = InvoiceAddition(id: UUID(0), amount: 790, currency: "CZK")
        let renamed = InvoiceAddition(
            id: original.id,
            amount: original.amount,
            currency: original.currency,
            name: "Fee"
        )
        let invoice = InvoiceSession(additions: [original], savedRate: nil, calendar: calendar, now: now)
        let initial = EarningsFeature.State(accountScope: scope, surface: .invoice, invoice: invoice)
        let expectedScope = scope
        let id = UUID(1)
        let store = TestStore(initialState: initial) { EarningsFeature() } withDependencies: {
            $0.uuid = .constant(id)
            $0.continuousClock = TestClock()
            $0.invoiceAdditions.save = { scope, additions in
                #expect(scope == expectedScope)
                #expect(additions == [renamed])
            }
        }
        await store.send(.view(.invoice(.rename(original.id, "Fee")))) { $0.operation = id }
        await store.receive(.invoiceSaveResponse(id, .success([renamed]), clearAmount: false)) {
            $0.operation = nil
            $0.invoice?.additions = [renamed]
        }
        await store.finish()
    }

    private func unlock(_ store: TestStoreOf<EarningsFeature>, invoice: InvoiceSession, id: UUID) async {
        await store.send(.interface(.unlockInvoice(useSavedRate: invoice.savedRate != nil, calendar: calendar))) {
            $0.pendingSurface = .invoice
            $0.operation = id
        }
        #expect(store.state.invoice == nil)
        await store.receive(.invoiceUnlockResponse(id, .success(invoice))) {
            $0.pendingSurface = nil
            $0.operation = nil
            $0.surface = .invoice
            $0.invoice = invoice
        }
    }

    private func verifyRemoval(
        _ store: TestStoreOf<EarningsFeature>, addition: InvoiceAddition, rejectWrite: LockIsolated<Bool>,
        failure: Failure
    ) async {
        rejectWrite.setValue(true)
        await store.send(.view(.invoice(.remove(addition.id)))) { $0.operation = UUID(4) }
        await store.receive(.invoiceSaveResponse(UUID(4), .failure(failure), clearAmount: false)) {
            $0.operation = nil
            $0.invoiceError = String(localized: .invoiceSaveFailed)
        }
        #expect(store.state.invoice?.additions == [addition])
        #expect(store.state.invoice?.amountDraft == "200")
        rejectWrite.setValue(false)
        await store.send(.view(.invoice(.remove(addition.id)))) {
            $0.operation = UUID(5)
            $0.invoiceError = nil
        }
        await store.receive(.invoiceSaveResponse(UUID(5), .success([]), clearAmount: false)) {
            $0.operation = nil
            $0.invoice?.additions = []
        }
    }
}
