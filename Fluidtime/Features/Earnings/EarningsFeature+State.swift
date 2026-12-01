import ComposableArchitecture
import Foundation

extension EarningsFeature {
    @ObservableState
    struct State: Equatable {
        var accountScope = ""
        var surface: Surface?
        var pendingSurface: Surface?
        var settings: EarningsSettings?
        var savedSettings: EarningsSettings?
        var invoice: InvoiceSession?
        var operation: UUID?
        var showsProgress = false
        var error: String?
        var invoiceError: String?

        var hasChanges: Bool {
            settings != savedSettings
        }
    }

    enum Surface: Equatable, Sendable { case settings, preview, invoice }

    @CasePathable
    enum Action: ViewAction, Equatable {
        case view(View)
        case interface(Interface)
        case unlockResponse(UUID, Result<EarningsSettings?, Failure>)
        case invoiceUnlockResponse(UUID, Result<InvoiceSession?, Failure>)
        case invoiceSaveResponse(UUID, Result<[InvoiceAddition], Failure>, clearAmount: Bool)
        case saveResponse(UUID, Failure?)
        case showProgress(UUID)
    }

    enum View: Equatable {
        case reveal(Surface)
        case conceal(Surface)
        case rateChanged(Decimal)
        case currencyChanged(String)
        case save
        case invoice(InvoiceAction)
    }

    enum Interface: Equatable {
        case contextChanged(String)
        case conceal(Surface)
        case unlockInvoice(useSavedRate: Bool, calendar: Calendar)
        case lock
    }

    enum InvoiceAction: Equatable {
        case edit(InvoiceEdit)
        case add(Locale)
        case rename(UUID, String)
        case remove(UUID)
    }

    enum InvoiceEdit: Equatable {
        case periodChanged(AnalysisPeriod)
        case customStartChanged(Date)
        case customEndChanged(Date)
        case rateChanged(String, Locale)
        case currencyChanged(String)
        case amountChanged(String)
        case nameChanged(String)
    }
}
