import AppIntents
import Foundation

/// Starts a new timer, stopping any running timer first.
struct StartTimerIntent: AppIntent {
    static let title: LocalizedStringResource = "Start timer"
    static let description = IntentDescription("Starts a new timer in Fluidtime. A running timer stops first.")
    static let openAppWhenRun = false

    static var parameterSummary: some ParameterSummary {
        Summary("Start \(\.$taskDescription) in \(\.$project)")
    }

    @Parameter(title: "Description", requestValueDialog: "What are you working on?")
    var taskDescription: String

    @Parameter(title: "Project")
    var project: ProjectEntity?

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard let controller = TimerIntentController.shared else { throw TimerIntentError.unavailable }
        let entry = try await controller.start(description: taskDescription, projectId: project?.id)
        return .result(dialog: IntentDialog(.intentsDialogStarted(entry.title)))
    }
}
