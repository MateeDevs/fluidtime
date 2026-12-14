import ComposableArchitecture
import Foundation

/// Bridges App Intents to the root store so Shortcuts, Siri, and Spotlight reuse the app's timer operations.
@MainActor
final class TimerIntentController {
    static var shared: TimerIntentController?

    private let store: StoreOf<AppFeature>
    private let readinessTimeout = Duration.seconds(20)

    init(store: StoreOf<AppFeature>) {
        self.store = store
    }

    func projects() async throws -> [Project] {
        try await waitUntilReady()
        return state.selectableProjects
    }

    func recentEntries() async throws -> [TimeEntry] {
        try await waitUntilReady()
        return state.data.distinctCompletedEntries(limit: RecentEntryEntity.indexLimit)
    }

    func projectName(_ id: String?) -> String? {
        guard let id else { return nil }
        return state.data.projects.first { $0.id == id }?.name
    }

    func start(description: String, projectId: String?) async throws -> TimeEntry {
        try await waitUntilIdle()
        await store.send(.interface(.startFromIntent(description: description, projectId: projectId))).finish()
        return try runningEntry()
    }

    func continueEntry(id: String) async throws -> TimeEntry {
        try await waitUntilIdle()
        guard let entry = state.data.entries.first(where: { $0.id == id && $0.end != nil }) else {
            throw TimerIntentError.entryUnavailable
        }
        await store.send(.view(.startRecent(entry))).finish()
        return try runningEntry()
    }

    func stop() async throws -> TimeEntry {
        try await waitUntilIdle()
        guard let active = state.active else { throw TimerIntentError.noRunningTimer }
        await store.send(.view(.stopTapped)).finish()
        try throwStoreError()
        guard state.active == nil else { throw TimerIntentError.unavailable }
        return active
    }

    private var state: AppFeature.State {
        store.state
    }

    private func runningEntry() throws -> TimeEntry {
        try throwStoreError()
        guard let active = state.active else { throw TimerIntentError.unavailable }
        return active
    }

    private func throwStoreError() throws {
        if let message = state.error {
            throw TimerIntentError.failed(message)
        }
    }

    /// Waits for credentials to be restored and the first synchronization to finish.
    private func waitUntilReady() async throws {
        let clock = ContinuousClock()
        let deadline = clock.now.advanced(by: readinessTimeout)
        while isPreparing(state) {
            guard clock.now < deadline else { throw TimerIntentError.unavailable }
            try await clock.sleep(for: .milliseconds(200))
        }
        guard state.isConnected, state.data.membership != nil, state.lastSynced != nil else {
            store.send(.interface(.openPrimaryInterface))
            throw TimerIntentError.notConnected
        }
    }

    /// Waits for in-flight synchronization so a timer change is never dropped as a busy operation.
    private func waitUntilIdle() async throws {
        try await waitUntilReady()
        let clock = ContinuousClock()
        let deadline = clock.now.advanced(by: readinessTimeout)
        while state.isBusy {
            guard clock.now < deadline else { throw TimerIntentError.busy }
            try await clock.sleep(for: .milliseconds(200))
        }
        guard state.canChangeAccount else { throw TimerIntentError.busy }
    }

    private func isPreparing(_ state: AppFeature.State) -> Bool {
        switch state.lifecycle {
        case .stopped, .restoring: true
        case .running: state.isConfigured && state.lastSynced == nil && (state.isBusy || state.error == nil)
        }
    }
}
