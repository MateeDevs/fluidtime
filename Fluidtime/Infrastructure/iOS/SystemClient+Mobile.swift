#if os(iOS)
    import ComposableArchitecture
    import UIKit

    extension SystemClient: DependencyKey {
        static let liveValue = Self(
            openURL: { UIApplication.shared.open($0) },
            // iOS manages the app lifecycle; there is no Quit command, Dock icon, or separate main window.
            quit: {},
            setDockIconVisible: { _ in },
            openMainWindow: {},
            showTimerFeedback: { TimerFeedbackHaptics.play($0) },
            // iOS doesn't expose system-wide idle time, so idle reminders aren't offered.
            idleSeconds: { 0 },
            exportCSV: { try await CSVExport.save($0) }
        )
    }
#endif
