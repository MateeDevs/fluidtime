#if os(iOS)
    import UIKit

    /// Confirms timer changes with haptics and a VoiceOver announcement instead of a floating panel.
    @MainActor
    enum TimerFeedbackHaptics {
        static func play(_ feedback: TimerFeedback) {
            let generator = UINotificationFeedbackGenerator()
            switch feedback {
            case .started, .stopped: generator.notificationOccurred(.success)
            case .failed: generator.notificationOccurred(.error)
            case .idleReminder, .longRunningReminder: generator.notificationOccurred(.warning)
            }
            let title = String(localized: feedback.title)
            let announcement = String(localized: .feedbackAnnouncement(title, feedback.detail))
            UIAccessibility.post(notification: .announcement, argument: announcement)
        }
    }
#endif
