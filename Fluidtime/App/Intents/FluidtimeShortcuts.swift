import AppIntents

/// Shortcuts offered in Spotlight, Siri, and the Shortcuts app without any setup.
struct FluidtimeShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartTimerIntent(),
            phrases: [
                "Start timer in \(.applicationName)",
                "Start tracking in \(.applicationName)",
                "Track time in \(.applicationName)"
            ],
            shortTitle: "Start timer",
            systemImageName: "play.fill"
        )
        AppShortcut(
            intent: ContinueTimerIntent(),
            phrases: [
                "Continue timer in \(.applicationName)",
                "Continue tracking in \(.applicationName)"
            ],
            shortTitle: "Continue timer",
            systemImageName: "clock.arrow.circlepath"
        )
        AppShortcut(
            intent: StopTimerIntent(),
            phrases: [
                "Stop timer in \(.applicationName)",
                "Stop tracking in \(.applicationName)"
            ],
            shortTitle: "Stop timer",
            systemImageName: "stop.fill"
        )
    }
}
