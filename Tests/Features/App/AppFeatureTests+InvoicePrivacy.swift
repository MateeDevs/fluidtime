import ComposableArchitecture
@testable import FluidtimeCore
import Foundation
import Testing

extension AppFeatureTests {
    @Test func `navigating away cancels pending invoice access and rejects a late response`() async {
        var initial = state
        initial.workspace.tab = .invoice
        initial.earnings.pendingSurface = .invoice
        initial.earnings.operation = id
        let scope = initial.accountScope
        let store = TestStore(initialState: initial) { AppFeature() } withDependencies: {
            $0.preferences.setWorkspace = { _ in }
        }
        await store.send(.workspace(.view(.binding(.set(\.tab, .overview))))) {
            $0.workspace.tab = .overview
            $0.preferences.workspace.navigation[scope] = WorkspaceNavigation(
                destination: WorkspaceFeature.Tab.overview.rawValue,
                showsSidebar: true
            )
        }
        await store.receive(.earnings(.interface(.conceal(.invoice)))) {
            $0.earnings = EarningsFeature.State(accountScope: scope)
        }
        let invoice = InvoiceSession(additions: [], savedRate: nil, calendar: user.calendar, now: date)
        await store.send(.earnings(.invoiceUnlockResponse(id, .success(invoice))))
        await store.finish()
    }

    @Test func `closing the main window clears an unlocked invoice`() async {
        var initial = state
        initial.workspace.tab = .invoice
        initial.isMainWindowOpen = true
        initial.earnings.surface = .invoice
        initial.earnings.invoice = InvoiceSession(additions: [], savedRate: nil, calendar: user.calendar, now: date)
        let scope = initial.accountScope
        let store = TestStore(initialState: initial) { AppFeature() } withDependencies: {
            $0.system.setDockIconVisible = { #expect(!$0) }
        }
        await store.send(.interface(.mainWindowOpenChanged(false))) { $0.isMainWindowOpen = false }
        await store.receive(.earnings(.interface(.conceal(.invoice)))) {
            $0.earnings = EarningsFeature.State(accountScope: scope)
        }
        await store.finish()
    }

    @Test(arguments: [true, false])
    func `changing the earnings setting locks invoice before changing its rate source`(_ enabled: Bool) async {
        var initial = state
        initial.workspace.tab = .invoice
        initial.preferences.workspace.earningsEnabled = enabled
        let savedRate = enabled ? EarningsSettings(currency: "CZK", hourlyRate: 750) : nil
        initial.earnings.invoice = InvoiceSession(
            additions: [],
            savedRate: savedRate,
            calendar: user.calendar,
            now: date
        )
        initial.earnings.surface = .invoice

        var updated = initial.preferences.workspace
        updated.earningsEnabled = !enabled
        let scope = initial.accountScope
        let store = TestStore(initialState: initial) { AppFeature() } withDependencies: {
            $0.preferences.setWorkspace = { _ in }
        }
        await store.send(.view(.workspacePreferencesChanged(updated))) {
            $0.preferences.workspace = updated
            $0.earnings = EarningsFeature.State(accountScope: scope)
        }
        await store.receive(.earnings(.interface(.lock)))
        await store.finish()
    }
}
