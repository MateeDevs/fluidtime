import AppKit
import ComposableArchitecture
@testable import FluidtimeCore
import Testing

extension ReviewPreviewFixtures {
    func editorCases() throws -> [ReviewPreviewCase] {
        let running = try #require(state.data.active)
        let completed = try #require(state.data.entries.first { $0.end != nil })
        let blank = Self.entry("draft", start: completed.start, end: completed.end, project: nil, description: "")
        let entries = [
            ("calendar-new", blank), ("calendar-edit", completed),
            ("editor-running", running), ("editor-completed", completed),
            ("editor-saving", completed), ("editor-error", completed),
            ("editor-long-description", completed), ("editor-no-project", completed)
        ]
        let cases = try entries.map { name, entry in
            var item = preview(name, .editor)
            var editor = try EntryEditorFeature.State(
                draft: EntryDraft(entry: entry), entry: entry,
                connection: #require(state.connection), membership: state.memberships[0],
                projects: state.availableProjects
            )
            if name.hasPrefix("calendar-") {
                editor.surface = .calendar
                editor.isNew = name == "calendar-new"
                item.size = NSSize(width: 380, height: 224)
            }
            if name == "editor-saving" {
                editor.isSaving = true; editor.showsProgress = true
            }
            if name == "editor-error" {
                editor.error = String(localized: .editorInvalidDates)
            }
            if name == "editor-long-description" {
                editor.draft.description = Array(
                    repeating: "Review navigation, onboarding, and accessibility with the product team.",
                    count: 5
                )
                .joined(separator: "\n")
            }
            if name == "editor-no-project" {
                editor.draft.projectId = ""
            }
            item.editor = editor
            return item
        }
        return try cases + inlineEditors(from: cases) + [preview("timer-suggestions", .suggestions)]
    }

    private func inlineEditors(from previews: [ReviewPreviewCase]) throws -> [ReviewPreviewCase] {
        var cases: [ReviewPreviewCase] = []
        let history = try #require(previews.first { $0.name == "editor-completed" }?.editor)
        var timer = try #require(previews.first { $0.name == "editor-running" }?.editor)
        timer.draft.start = timer.draft.start.addingTimeInterval(-900)
        cases.append(preview("settings-tracking-editing", .settings(.tracking)) {
            $0.destination = .historyEditors(.init(editors: [history]))
        })
        for width in [820, 1160] {
            var item = preview("history-edit-\(width)", .main) {
                $0.workspace.tab = .history
                $0.workspace.history.period = .last30Days
                $0.destination = .historyEditors(.init(editors: [history]))
            }
            item.size.width = CGFloat(width)
            cases.append(item)
        }
        cases.append(preview("history-edit-multiple", .main) {
            $0.workspace.tab = .history
            $0.workspace.history.period = .last30Days
            $0.destination = .historyEditors(.init(editors: [timer, history]))
        })
        timer.surface = .timerWindow
        cases.append(preview("timer-edit", .main) {
            $0.workspace.tab = .timer
            $0.destination = .editor(timer)
        })
        timer.surface = .timerPanel
        cases.append(preview("menu-edit", .menu) { $0.destination = .editor(timer) })
        return cases
    }

    func feedbackCases() throws -> [ReviewPreviewCase] {
        let running = try #require(state.active)
        let completed = try #require(state.data.entries.first { $0.end != nil })
        let long = Self.entry("long", start: now.addingTimeInterval(-2700), end: nil,
                              description: Self.longDescription)
        return [
            preview("feedback-started", .feedback(.started(running))),
            preview("feedback-started-long", .feedback(.started(long))),
            preview("feedback-stopped", .feedback(.stopped(completed))),
            preview("feedback-failed", .feedback(.failed)),
            preview("feedback-idle-reminder", .feedback(.idleReminder)),
            preview("feedback-long-reminder", .feedback(.longRunningReminder))
        ]
    }
}
