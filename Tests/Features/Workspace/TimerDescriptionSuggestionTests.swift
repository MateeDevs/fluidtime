@testable import FluidtimeCore
import Foundation
import Testing

struct TimerDescriptionSuggestionTests {
    typealias Suggestion = TimerDescriptionSuggestion

    @Test func `matches newest five distinct completed descriptions and selectable projects`() {
        let project = Project(id: "visible", name: "Project", color: "", isArchived: false, isBillable: true)
        let history = [
            entry(1, "Review oldest"), entry(2, "Review"), entry(3, "Review notes"),
            entry(4, "Review plan"), entry(5, "Peer review"), entry(6, "Review", project: project.id),
            entry(7, " Review "), entry(8, "Review hidden", project: "hidden"),
            entry(9, "Review running", completed: false), entry(10, "Unrelated")
        ]
        let matches = Suggestion.matches("  rEvIeW\n", projectID: "", history: history, projects: [project])
        #expect(matches == [
            Suggestion(description: " Review ", projectID: nil),
            Suggestion(description: "Review", projectID: project.id),
            Suggestion(description: "Peer review", projectID: nil),
            Suggestion(description: "Review plan", projectID: nil),
            Suggestion(description: "Review notes", projectID: nil)
        ])
        #expect(Suggestion.matches(" \n", projectID: "", history: history, projects: [project]).isEmpty)
    }

    @Test func `exact matches skip the selected pair before limiting suggestions`() {
        let project = Project(id: "work", name: "Work", color: "", isArchived: false, isBillable: true)
        let history = (1 ... 5).map { entry($0, "Review \($0)") } +
            [entry(6, "Review"), entry(7, " Review ", project: project.id)]
        let results = Suggestion.matches("Review", projectID: project.id, history: history, projects: [project])
        #expect(results.count == 5)
        #expect(results.first == Suggestion(description: "Review", projectID: nil))
        #expect(Suggestion.matches(" Review ", projectID: "", history: [entry(1, "Review")], projects: []).isEmpty)
    }

    @Test func `return confirms the highlighted description and project or the first available pair`() {
        let first = Suggestion(description: "Review", projectID: "work")
        let second = Suggestion(description: "Review", projectID: nil)
        let options = [first, second]
        #expect(Suggestion.confirmed(in: options, highlighted: nil) == first)
        #expect(Suggestion.confirmed(in: options, highlighted: second) == second)
        #expect(Suggestion.confirmed(in: [first], highlighted: second) == first)
        #expect(Suggestion.confirmed(in: [], highlighted: second) == nil)
    }

    private func entry(
        _ index: Int, _ description: String, project: String? = nil, completed: Bool = true
    ) -> TimeEntry {
        let start = Date(timeIntervalSinceReferenceDate: Double(index))
        return AlphaSampleData.entry(String(index), start: start, end: completed ? start.addingTimeInterval(1) : nil,
                                     project: project, description: description)
    }
}
