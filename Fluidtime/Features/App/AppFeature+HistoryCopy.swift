import ComposableArchitecture
import Foundation

extension AppFeature {
    func copyHistoryEntry(_ entry: TimeEntry, split: Date?, state: inout State) -> Effect<Action> {
        guard state.canChangeAccount, let connection = state.connection,
              let membership = state.data.membership, membership.organization.id == entry.organizationId,
              state.user?.id == entry.userId, state.data.entries.contains(entry),
              let end = entry.end, end > entry.start else { return .none }
        let start = split ?? entry.start
        guard start < end, split == nil || start > entry.start else { return .none }
        let interval = DateInterval(start: start, end: end)
        let id = beginWork(&state)
        return work(id: id) { [client] send in
            var saved: [TimeEntry] = []
            do {
                try await Self.checkHistoryEntry(entry, membership: membership, connection: connection, client: client)
                try Task.checkCancellation()
                let copy = try await client.createCompleted(connection, membership, entry, interval)
                saved.append(copy)
                if let split {
                    // Create the second half first so an interrupted split never discards tracked time.
                    try Task.checkCancellation()
                    try await Self.checkHistoryEntry(
                        entry,
                        membership: membership,
                        connection: connection,
                        client: client
                    )
                    try Task.checkCancellation()
                    let update = EntryUpdate(entry: entry, memberId: membership.id, change: .stop(split))
                    try await saved.append(client.update(connection, update))
                }
                try Task.checkCancellation()
                await send(.historyCopyFinished(id, saved, nil))
            } catch {
                guard !Task.isCancelled else { return }
                let failure = saved
                    .isEmpty ? Failure(error) : Failure(AppError.message(String(localized: .entrySplitPartial)))
                await send(.historyCopyFinished(id, saved, failure))
            }
        }
    }

    private static func checkHistoryEntry(
        _ entry: TimeEntry, membership: Membership, connection: Connection, client: SolidtimeClient
    ) async throws {
        let matches = try await client.matchesCompleted(connection, membership, entry)
        try Task.checkCancellation()
        let active = try await client.activeEntry(connection)
        guard matches, active?.id != entry.id else {
            throw AppError.message(String(localized: .historyEntryChanged))
        }
    }

    func finishHistoryCopy(id: UUID, entries: [TimeEntry], failure: Failure?, state: inout State) -> Effect<Action> {
        guard state.workID == id else { return .none }
        finishWork(&state)
        for entry in entries {
            state.data.apply(entry, at: now)
        }
        state.data.lastFullSync = nil
        state.error = failure?.message
        return .cancel(id: CancelID.progress)
    }
}
