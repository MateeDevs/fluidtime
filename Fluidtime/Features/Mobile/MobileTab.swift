#if os(iOS)
    /// A top-level iPhone or iPad destination. Workspace selection stays in `WorkspaceFeature`, and
    /// Settings visibility uses the same app state as the macOS Settings window.
    enum MobileTab: Hashable {
        case workspace(WorkspaceFeature.Tab)
        case reports
        case settings

        /// iPhone groups reports under one tab so the tab bar keeps five destinations.
        static let reportTabs: [WorkspaceFeature.Tab] = [.overview, .analysis, .daily, .invoice]
    }
#endif
