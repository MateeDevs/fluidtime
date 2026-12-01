import ComposableArchitecture
import Foundation

extension EarningsFeature {
    func unlock<Value: Sendable>(
        _ surface: Surface, state: inout State, load: @escaping @Sendable (String) async throws -> Value,
        response: @escaping @Sendable (UUID, Result<Value?, Failure>) -> Action
    ) -> Effect<Action> {
        guard !state.accountScope.isEmpty, state.operation == nil else { return .none }
        let id = uuid()
        let scope = state.accountScope
        state = State(accountScope: scope, pendingSurface: surface, operation: id)
        return .merge(
            .run { [biometrics] send in
                do {
                    let authenticated = try await biometrics.authenticate()
                    try Task.checkCancellation()
                    let value = try await authenticated ? load(scope) : nil
                    try Task.checkCancellation()
                    await send(response(id, .success(value)))
                } catch {
                    guard !Task.isCancelled else { return }
                    await send(response(id, .failure(Failure(error))))
                }
            }.cancellable(id: CancelID.operation, cancelInFlight: true),
            progress(id)
        )
    }

    func save(_ state: inout State) -> Effect<Action> {
        guard state.surface == .settings, state.operation == nil, state.hasChanges,
              let settings = state.settings else { return .none }
        guard !settings.hourlyRate.isNaN, settings.hourlyRate >= 0 else {
            state.error = String(localized: .earningsValidRate)
            return .none
        }
        let id = uuid()
        let scope = state.accountScope
        state.operation = id
        state.error = nil
        return .merge(
            .run { [earnings] send in
                do {
                    try Task.checkCancellation()
                    try earnings.save(scope, settings)
                    try Task.checkCancellation()
                    await send(.saveResponse(id, nil))
                } catch {
                    guard !Task.isCancelled else { return }
                    await send(.saveResponse(id, Failure(error)))
                }
            }.cancellable(id: CancelID.operation, cancelInFlight: true),
            progress(id)
        )
    }

    func finishOperation(_ state: inout State) -> Effect<Action> {
        state.operation = nil
        state.showsProgress = false
        return .cancel(id: CancelID.progress)
    }

    func progress(_ id: UUID) -> Effect<Action> {
        .run { [clock] send in
            try await clock.sleep(for: .seconds(2))
            await send(.showProgress(id))
        }.cancellable(id: CancelID.progress, cancelInFlight: true)
    }
}
