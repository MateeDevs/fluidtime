import Foundation

struct TimerDescriptionSuggestion: Hashable, Identifiable {
    let description: String
    let projectID: String?
    var id: Self {
        self
    }

    static func matches(_ text: String, projectID: String, history: [TimeEntry], projects: [Project]) -> [Self] {
        let query = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return [] }
        let allowed = Set(projects.map(\.id))
        let matches = history.filter { entry in
            entry.end != nil && entry.description?.localizedStandardContains(query) == true &&
                (entry.projectId.map(allowed.contains) ?? true)
        }.sorted { $0.start > $1.start }
        var seen = Set<Self>()
        var suggestions: [Self] = []
        for entry in matches {
            let pair = Self(description: entry.title, projectID: entry.projectId)
            if (pair.projectID ?? "") == projectID, pair.description == query { continue }
            guard seen.insert(pair).inserted, let description = entry.description else { continue }
            suggestions.append(Self(description: description, projectID: entry.projectId))
            if suggestions.count == 5 {
                break
            }
        }
        return suggestions
    }

    static func confirmed(in options: [Self], highlighted: Self?) -> Self? {
        if let highlighted, options.contains(highlighted) {
            return highlighted
        }
        return options.first
    }
}
