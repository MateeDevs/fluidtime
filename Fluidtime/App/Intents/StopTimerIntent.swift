import AppIntents
import Foundation

/// Stops the running Solidtime timer, including one started in another organization.
struct StopTimerIntent: AppIntent {
    static let title: LocalizedStringResource = "Stop timer"
    static let description = IntentDescription("Stops the running timer in Fluidtime.")
    static let openAppWhenRun = false

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard let controller = TimerIntentController.shared else { throw TimerIntentError.unavailable }
        let stopped = try await controller.stop()
        return .result(dialog: IntentDialog(.intentsDialogStopped(stopped.title)))
    }
}
