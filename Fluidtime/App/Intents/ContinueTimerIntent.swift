import AppIntents
import Foundation

/// Starts a new timer from a recent entry. Spotlight runs this when a recent entry result is chosen.
struct ContinueTimerIntent: AppIntent {
    static let title: LocalizedStringResource = "Continue timer"
    static let description = IntentDescription(
        "Starts a new timer with the description and project of a recent entry. A running timer stops first."
    )
    static let openAppWhenRun = false

    static var parameterSummary: some ParameterSummary {
        Summary("Continue \(\.$entry)")
    }

    @Parameter(title: "Recent entry")
    var entry: RecentEntryEntity

    init() {}

    init(entry: RecentEntryEntity) {
        self.entry = entry
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard let controller = TimerIntentController.shared else { throw TimerIntentError.unavailable }
        let started = try await controller.continueEntry(id: entry.id)
        return .result(dialog: IntentDialog(.intentsDialogStarted(started.title)))
    }
}
