import ComposableArchitecture

@DependencyClient
struct InvoiceAdditionsClient: Sendable {
    var load: @Sendable (String) async throws -> [InvoiceAddition]
    var save: @Sendable (String, [InvoiceAddition]) async throws -> Void
}

extension InvoiceAdditionsClient: TestDependencyKey {
    static let testValue = Self()
}

extension DependencyValues {
    var invoiceAdditions: InvoiceAdditionsClient {
        get { self[InvoiceAdditionsClient.self] }
        set { self[InvoiceAdditionsClient.self] = newValue }
    }
}
