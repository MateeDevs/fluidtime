#if os(iOS)
    import ComposableArchitecture

    extension LoginItemClient: DependencyKey {
        /// iOS apps can't register as login items.
        static let liveValue = Self(status: { .unavailable }, setEnabled: { _ in }, openSettings: {})
    }
#endif
