import ComposableArchitecture
import Foundation

extension AppFeature {
    func handleInterface(_ action: Action.Interface, state: inout State) -> Effect<Action> {
        switch action {
        case .start:
            return startLifecycle(&state)
        case .shutdown:
            return shutdown(&state)
        case .toggleMenuBar:
            return handleMenuBarPresentation(!state.isMenuBarPresented, state: &state)
        case .toggleTimer:
            if !state.isConnected || state.data.membership == nil || state.lastSynced == nil {
                return .run { [system] _ in await system.openMainWindow() }
            }
            return toggleTimer(&state)
        case .openPrimaryInterface:
            return .run { [system] _ in await system.openMainWindow() }
        case let .startFromIntent(description, projectId):
            guard state.canChangeAccount else { return .none }
            state.description = description
            state.projectId = projectId ?? ""
            return startTimer(&state, stoppingActiveEntry: true)
        case let .menuBarPresentationChanged(isPresented):
            return handleMenuBarPresentation(isPresented, state: &state)
        case .settingsWindowOpenChanged, .mainWindowOpenChanged:
            return handleWindowEvent(action, state: &state)
        }
    }

    private func handleMenuBarPresentation(_ isPresented: Bool, state: inout State) -> Effect<Action> {
        state.isMenuBarPresented = isPresented
        if !isPresented {
            state.cancelInlineEditor(on: .timerPanel)
        }
        return .none
    }

    private func handleWindowEvent(_ action: Action.Interface, state: inout State) -> Effect<Action> {
        switch action {
        case let .settingsWindowOpenChanged(isOpen):
            guard state.isSettingsWindowOpen != isOpen else { return .none }
            state.isSettingsWindowOpen = isOpen
            let showDock = state.showsDockIcon
            let hasPrivateValues = state.earnings.surface == .settings || state.earnings.pendingSurface == .settings
            let privacy: Effect<Action> = !isOpen && hasPrivateValues
                ? .send(.earnings(.interface(.conceal(.settings)))) : .none
            return .merge(privacy, .run { [system] _ in await system.setDockIconVisible(showDock) })
        case let .mainWindowOpenChanged(isOpen):
            guard state.isMainWindowOpen != isOpen else { return .none }
            state.isMainWindowOpen = isOpen
            if !isOpen {
                if state.destination?.splitEntry != nil {
                    state.destination = nil
                }
                state.cancelInlineEditor(on: .calendar)
                state.cancelInlineEditor(on: .history)
                state.cancelInlineEditor(on: .timerWindow)
            }
            let showDock = state.showsDockIcon
            let surface = state.earnings.surface ?? state.earnings.pendingSurface
            let privacy: Effect<Action> = if !isOpen, let surface, surface != .settings {
                .send(.earnings(.interface(.conceal(surface))))
            } else {
                .none
            }
            return .merge(privacy, .run { [system] _ in await system.setDockIconVisible(showDock) })
        default: return .none
        }
    }

    private func startLifecycle(_ state: inout State) -> Effect<Action> {
        guard state.lifecycle == .stopped else { return .none }
        let id = uuid()
        state.lifecycle = .restoring(id)
        let saved = preferences.load()
        state.theme = saved.theme
        return .merge(
            .run { [credentials] send in
                do {
                    let url = try Connection(instance: saved.instance, token: "lookup").instance
                    let token = try credentials.read(url)
                    try Task.checkCancellation()
                    let connection = try token.map { try Connection(instance: saved.instance, token: $0) }
                    await send(.restored(id, saved, .success(connection)))
                } catch {
                    guard !Task.isCancelled else { return }
                    await send(.restored(id, saved, .failure(Failure(error))))
                }
            },
            .run { [clock] send in
                for await _ in clock.timer(interval: .seconds(30)) {
                    try Task.checkCancellation()
                    await send(.refreshRequested(full: false))
                }
            }
        )
        .cancellable(id: CancelID.lifecycle, cancelInFlight: true)
    }

    func finishRestoration(
        _ id: UUID, saved: AppPreferences, result: Result<Connection?, Failure>, state: inout State
    ) -> Effect<Action> {
        guard state.lifecycle == .restoring(id) else { return .none }
        state.lifecycle = .running(id)
        // The user can change appearance while Keychain is still loading.
        let theme = state.theme
        state.preferences = saved
        state.theme = theme
        state.instanceAddress = saved.instance
        switch result {
        case let .success(connection):
            state.connection = connection
            return refresh(&state, full: true)
        case let .failure(error):
            state.error = error.message
            return .none
        }
    }
}
