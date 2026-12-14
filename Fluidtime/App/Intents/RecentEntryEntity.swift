import AppIntents
import CoreSpotlight
import Foundation

/// A recently tracked description and project pair that can be continued from Spotlight, Shortcuts, or Siri.
struct RecentEntryEntity: AppEntity, Equatable {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Recent entry")
    static let defaultQuery = RecentEntryEntityQuery()
    /// Spotlight indexes more entries than the menu shows so older work stays searchable.
    static let indexLimit = 50

    let id: String
    let taskDescription: String
    let projectName: String?
    let lastUsedAt: Date

    var displayRepresentation: DisplayRepresentation {
        let description = taskDescription.isEmpty ? String(localized: .noDescription) : taskDescription
        // Spotlight shows only the title, so the project goes into it.
        let title = projectName.map { "\(description) – \($0)" } ?? description
        return DisplayRepresentation(title: "\(title)", image: .init(systemName: "clock.arrow.circlepath"))
    }

    init(_ entry: TimeEntry, projectName: String?) {
        id = entry.id
        taskDescription = entry.description?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        self.projectName = projectName
        lastUsedAt = entry.end ?? entry.start
    }
}

@available(macOS 15, *)
extension RecentEntryEntity: IndexedEntity {
    var attributeSet: CSSearchableItemAttributeSet {
        let attributes = defaultAttributeSet
        attributes.keywords = [taskDescription, projectName].compactMap(\.self).filter { !$0.isEmpty }
        // Rank Spotlight suggestions by recency rather than by title.
        attributes.lastUsedDate = lastUsedAt
        attributes.contentModificationDate = lastUsedAt
        return attributes
    }
}

struct RecentEntryEntityQuery: EntityStringQuery {
    func entities(for identifiers: [RecentEntryEntity.ID]) async throws -> [RecentEntryEntity] {
        try await recentEntries().filter { identifiers.contains($0.id) }
    }

    func entities(matching string: String) async throws -> [RecentEntryEntity] {
        let entries = try await recentEntries()
        guard !string.isEmpty else { return entries }
        return entries.filter {
            $0.taskDescription.localizedCaseInsensitiveContains(string)
                || $0.projectName?.localizedCaseInsensitiveContains(string) == true
        }
    }

    func suggestedEntities() async throws -> [RecentEntryEntity] {
        try await recentEntries()
    }

    @MainActor
    private func recentEntries() async throws -> [RecentEntryEntity] {
        guard let controller = TimerIntentController.shared else { throw TimerIntentError.unavailable }
        return try await controller.recentEntries().map {
            RecentEntryEntity($0, projectName: controller.projectName($0.projectId))
        }
    }
}
