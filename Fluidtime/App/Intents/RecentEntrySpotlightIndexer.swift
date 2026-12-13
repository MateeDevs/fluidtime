import AppIntents
import ComposableArchitecture
import CoreSpotlight
import Foundation
import Observation

/// Keeps Spotlight's recent entry results in step with the signed-in account's history.
@MainActor
final class RecentEntrySpotlightIndexer {
    private let store: StoreOf<AppFeature>
    private var indexed: [RecentEntryEntity]?
    private var task: Task<Void, Never>?

    init(store: StoreOf<AppFeature>) {
        self.store = store
    }

    func start() {
        observe()
    }

    private func observe() {
        let entities = withObservationTracking {
            Self.entities(lifecycle: store.lifecycle, isConfigured: store.isConfigured, data: store.data)
        } onChange: { [weak self] in
            Task { @MainActor in self?.observe() }
        }
        guard let entities, entities != indexed else { return }
        indexed = entities
        let previous = task
        task = Task {
            await previous?.value
            await Self.replaceIndex(with: entities)
        }
    }

    /// Returns `nil` while the session is still loading so existing results survive app launch.
    private static func entities(
        lifecycle: AppFeature.Lifecycle, isConfigured: Bool, data: SessionData
    ) -> [RecentEntryEntity]? {
        guard case .running = lifecycle else { return nil }
        guard isConfigured else { return [] }
        guard data.lastSynced != nil else { return nil }
        // An account or organization change clears history first, so stale results are removed with it.
        guard data.user != nil, data.membership != nil else { return [] }
        return data.distinctCompletedEntries(limit: RecentEntryEntity.indexLimit).map { entry in
            RecentEntryEntity(entry, projectName: entry.projectId.flatMap { id in
                data.projects.first { $0.id == id }?.name
            })
        }
    }

    private static func replaceIndex(with entities: [RecentEntryEntity]) async {
        guard #available(macOS 15, *) else { return }
        let index = CSSearchableIndex.default()
        try? await index.deleteAppEntities(ofType: RecentEntryEntity.self)
        if !entities.isEmpty {
            try? await index.indexAppEntities(entities)
        }
        FluidtimeShortcuts.updateAppShortcutParameters()
    }
}
