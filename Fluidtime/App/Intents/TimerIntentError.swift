import Foundation

/// Errors reported to Shortcuts, Siri, and Spotlight when a timer intent cannot finish.
enum TimerIntentError: Error, Equatable, CustomLocalizedStringResourceConvertible {
    case notConnected
    case unavailable
    case busy
    case noRunningTimer
    case entryUnavailable
    case failed(String)

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .notConnected: .intentsErrorNotConnected
        case .unavailable: .intentsErrorUnavailable
        case .busy: .intentsErrorBusy
        case .noRunningTimer: .intentsErrorNoRunningTimer
        case .entryUnavailable: .intentsErrorEntryUnavailable
        case let .failed(message): .intentsErrorFailed(message)
        }
    }
}
