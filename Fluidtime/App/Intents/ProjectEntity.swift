import AppIntents
import Foundation

/// A Solidtime project that can be chosen when starting a timer from Shortcuts or Siri.
struct ProjectEntity: AppEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Project")
    static let defaultQuery = ProjectEntityQuery()

    let id: String
    let name: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", image: .init(systemName: "folder.fill"))
    }

    init(_ project: Project) {
        id = project.id
        name = project.name
    }
}

struct ProjectEntityQuery: EntityStringQuery {
    func entities(for identifiers: [ProjectEntity.ID]) async throws -> [ProjectEntity] {
        try await projects().filter { identifiers.contains($0.id) }
    }

    func entities(matching string: String) async throws -> [ProjectEntity] {
        try await projects().filter { $0.name.localizedCaseInsensitiveContains(string) }
    }

    func suggestedEntities() async throws -> [ProjectEntity] {
        try await projects()
    }

    @MainActor
    private func projects() async throws -> [ProjectEntity] {
        guard let controller = TimerIntentController.shared else { throw TimerIntentError.unavailable }
        return try await controller.projects().map(ProjectEntity.init)
    }
}
