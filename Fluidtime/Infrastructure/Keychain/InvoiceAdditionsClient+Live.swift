import ComposableArchitecture
import Foundation

extension InvoiceAdditionsClient: DependencyKey {
    static let liveValue: Self = {
        let storage = InvoiceAdditionsStore()
        return Self(
            load: { try await storage.load($0) },
            save: { try await storage.save($1, scope: $0) }
        )
    }()
}

/// Keep a reload ordered after any Keychain write already in progress when Invoice was locked.
private actor InvoiceAdditionsStore {
    private let store = KeychainItemStore(
        service: "cz.matee.fluidtime.invoice-additions",
        accessibility: .privateValues
    )

    func load(_ scope: String) throws -> [InvoiceAddition] {
        try Task.checkCancellation()
        do {
            return try store.read(account: scope) { try? JSONDecoder().decode([InvoiceAddition].self, from: $0) } ?? []
        } catch { throw AppError.message(String(localized: .invoiceReadFailed)) }
    }

    func save(_ additions: [InvoiceAddition], scope: String) throws {
        try Task.checkCancellation()
        do {
            try store.save(JSONEncoder().encode(additions), account: scope)
        } catch { throw AppError.message(String(localized: .invoiceSaveFailed)) }
    }
}
