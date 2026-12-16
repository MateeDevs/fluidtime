import ComposableArchitecture
import Foundation

extension SolidtimeClient: DependencyKey {
    static let liveValue = Self.live(
        session: URLSession(configuration: .ephemeral, delegate: NoRedirectDelegate(), delegateQueue: nil)
    )

    static func live(session: URLSession) -> Self {
        Self(
            user: { try await SolidtimeAPI(connection: $0, session: session).user() },
            memberships: { try await SolidtimeAPI(connection: $0, session: session).memberships() },
            activeEntry: { try await SolidtimeAPI(connection: $0, session: session).activeEntry() },
            projects: { try await SolidtimeAPI(connection: $0, session: session).projects(organization: $1) },
            entries: { try await SolidtimeAPI(connection: $0, session: session).entries(membership: $1, since: $2) },
            create: {
                try await SolidtimeAPI(connection: $0, session: session).create(
                    membership: $1, description: $2, project: $3, at: $4
                )
            },
            matchesCompleted: { connection, membership, entry in
                guard let end = entry.end else { return false }
                let api = SolidtimeAPI(connection: connection, session: session)
                let entries = try await api.entries(membership: membership, since: entry.start.addingTimeInterval(-1),
                                                    until: end.addingTimeInterval(1))
                return entries.contains(entry)
            },
            createCompleted: {
                try await SolidtimeAPI(connection: $0, session: session).createCompleted(
                    membership: $1,
                    entry: $2,
                    interval: $3
                )
            },
            delete: { try await SolidtimeAPI(connection: $0, session: session).delete($1) },
            update: { connection, update in
                try await SolidtimeAPI(connection: connection, session: session).update(
                    update.entry, memberId: update.memberId, changes: update.body
                )
            }
        )
    }
}
