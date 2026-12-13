#if os(iOS)
    import ComposableArchitecture
    import SwiftUI

    /// One workspace destination in its own navigation stack, with pull to refresh and native toolbar actions.
    struct MobileWorkspacePage: View {
        @Bindable var store: StoreOf<WorkspaceFeature>
        let app: StoreOf<AppFeature>
        let tab: WorkspaceFeature.Tab
        /// When set, the navigation title becomes a menu for switching between these destinations.
        var reportTabs: [WorkspaceFeature.Tab] = []

        private var isBusy: Bool {
            app.isBusy || app.destination != nil
        }

        var body: some View {
            NavigationStack {
                if reportTabs.isEmpty {
                    decoratedPage
                } else {
                    decoratedPage
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbarTitleMenu {
                            Picker(.workspaceReports, selection: $store.tab) {
                                ForEach(reportTabs) { tab in
                                    Label(tab.title, systemImage: tab.symbol).tag(Optional(tab))
                                }
                            }
                        }
                }
            }
        }

        private var decoratedPage: some View {
            page
                .id(app.accountScope)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .safeAreaInset(edge: .top, spacing: 0) { MobileBanners(store: app) }
                .navigationTitle(Text(tab.title))
                .toolbar { MobilePageToolbar(store: store, app: app, tab: tab, isBusy: isBusy) }
                .refreshable { await app.send(.view(.refreshTapped)).finish() }
        }

        @ViewBuilder
        private var page: some View {
            let preferences = app.preferences.workspace
            switch tab {
            case .timer:
                WorkspaceTimerPage(store: app)
            case .history:
                MobileHistoryPage(store: store, app: app, isBusy: isBusy)
            case .calendar:
                EntryCalendarView(
                    data: app.data,
                    canEdit: !isBusy || app.isRefreshingEntries,
                    edit: { app.send(.view(.editTapped($0, surface: .sheet))) }
                )
            case .invoice:
                InvoiceView(store: app.scope(state: \.earnings, action: \.earnings), data: app.data) {
                    app.send(.view(.unlockInvoice))
                }
            case .overview, .analysis, .daily:
                AnalyticsView(store: store, earnings: app.scope(state: \.earnings, action: \.earnings),
                              data: app.data, preferences: preferences, tab: tab)
            }
        }
    }

    /// History with system search, keyboard focus for Find, and filters in a sheet.
    private struct MobileHistoryPage: View {
        @Bindable var store: StoreOf<WorkspaceFeature>
        let app: StoreOf<AppFeature>
        let isBusy: Bool
        @FocusState private var searchFocused: Bool

        var body: some View {
            EntryHistoryView(
                store: store,
                app: app,
                data: app.data,
                preferences: app.preferences.workspace,
                isBusy: isBusy && !app.isRefreshingEntries
            )
            .searchable(text: $store.history.search, prompt: Text(.historySearch))
            .searchFocused($searchFocused)
            .task(id: store.searchFocusRequest) {
                if store.searchFocusRequest > 0 {
                    searchFocused = true
                }
            }
        }
    }

    private struct MobilePageToolbar: ToolbarContent {
        @Bindable var store: StoreOf<WorkspaceFeature>
        let app: StoreOf<AppFeature>
        let tab: WorkspaceFeature.Tab
        let isBusy: Bool
        @State private var filtersPresented = false

        var body: some ToolbarContent {
            switch tab {
            case .history:
                ToolbarItemGroup(placement: .topBarTrailing) {
                    AnalysisPeriodPicker(period: $store.history.period).disabled(app.destination != nil)
                    Button { filtersPresented = true } label: {
                        Label(
                            .historyFilters,
                            systemImage: store.history.projectId != "all" || store.history.billability != .all
                                ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle"
                        )
                    }
                    .disabled(app.destination != nil)
                    .sheet(isPresented: $filtersPresented) {
                        NavigationStack {
                            HistoryFilterControls(store: store, projects: app.data.projects)
                                .navigationTitle(Text(.historyFilters))
                                .navigationBarTitleDisplayMode(.inline)
                                .toolbar {
                                    ToolbarItem(placement: .confirmationAction) {
                                        Button(.projectsDone) { filtersPresented = false }
                                    }
                                }
                        }
                        .presentationDetents([.medium, .large])
                    }
                    WorkspaceExportButton(store: store, data: app.data,
                                          lunchWindow: app.preferences.workspace.lunchWindow,
                                          isBusy: isBusy && !app.isRefreshingEntries)
                }
            case .overview, .analysis, .daily:
                ToolbarItem(placement: .topBarTrailing) {
                    AnalysisPeriodPicker(period: $store.analysisPeriod)
                }
            case .timer, .calendar, .invoice:
                ToolbarItem(placement: .topBarTrailing) { EmptyView() }
            }
        }
    }
#endif
