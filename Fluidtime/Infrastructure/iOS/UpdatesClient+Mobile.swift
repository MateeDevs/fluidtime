#if os(iOS)
    import ComposableArchitecture

    extension UpdatesClient: DependencyKey {
        /// The App Store or TestFlight installs iOS updates; Sparkle is macOS only.
        static let liveValue = Self(
            start: {},
            statuses: {
                AsyncStream { continuation in
                    continuation.yield(UpdateStatus())
                    continuation.finish()
                }
            },
            check: {},
            setAutomaticChecks: { _ in },
            setAutomaticInstallation: { _ in }
        )
    }
#endif
