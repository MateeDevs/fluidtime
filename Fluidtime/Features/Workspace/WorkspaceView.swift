#if os(macOS)
    import ComposableArchitecture
    import SwiftUI

    @ViewAction(for: WorkspaceFeature.self)
    struct WorkspaceView<Header: View>: View {
        @Bindable var store: StoreOf<WorkspaceFeature>
        let app: StoreOf<AppFeature>
        let earnings: StoreOf<EarningsFeature>
        let data: SessionData
        let preferences: WorkspacePreferences
        let scope: String
        let isBusy: Bool
        let unlockInvoice: () -> Void
        @ViewBuilder let header: Header

        var body: some View {
            NavigationSplitView(columnVisibility: .constant(.all)) {
                sidebar
                    .toolbar(removing: .sidebarToggle)
            } detail: {
                VStack(spacing: 0) {
                    header.fixedSize(horizontal: false, vertical: true)
                    page(store.tab ?? .timer)
                        .id(scope)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .toolbar {
                    WorkspaceToolbar(store: store, app: app, data: data, preferences: preferences, isBusy: isBusy)
                }
                .background { WorkspaceSidebarWidth().allowsHitTesting(false) }
                .navigationTitle(Text((store.tab ?? .timer).title))
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
            }
            .task(id: scope + (data.user?.timezone ?? "") + (data.user?.weekStart ?? "")) {
                await send(.appeared(scope, data.user?.calendar ?? .current)).finish()
            }
        }

        private var sidebar: some View {
            List(selection: $store.tab) {
                WorkspaceSidebarTimer(store: app)
                    .tag(WorkspaceFeature.Tab.timer)
                destinations(.settingsWorkspace, tabs: [.overview, .history, .calendar])
                destinations(.workspaceReports, tabs: [.analysis, .daily, .invoice])
            }
            .listStyle(.sidebar)
            .safeAreaInset(edge: .bottom, spacing: 0) { WorkspaceAccountFooter(store: app) }
            .navigationTitle(Text(.fluidtime))
            .frame(width: WorkspaceSidebarWidth.width)
            .navigationSplitViewColumnWidth(WorkspaceSidebarWidth.width)
        }

        @ViewBuilder
        private func destinations(_ title: LocalizedStringResource, tabs: [WorkspaceFeature.Tab]) -> some View {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.top, 8)
                .accessibilityAddTraits(.isHeader)
                .selectionDisabled()
            ForEach(tabs) { tab in
                NavigationLink(value: tab) { Label(tab.title, systemImage: tab.symbol) }
            }
        }

        private var calendarEditor: StoreOf<EntryEditorFeature>? {
            guard app.destination?.editor?.surface == .calendar else { return nil }
            return app.scope(state: \.destination?.editor, action: \.destination.editor)
        }

        @ViewBuilder
        private func page(_ tab: WorkspaceFeature.Tab) -> some View {
            switch tab {
            case .timer:
                WorkspaceTimerPage(store: app)
            case .history:
                EntryHistoryView(
                    store: store,
                    app: app,
                    data: data,
                    preferences: preferences,
                    isBusy: isBusy && !app.isRefreshingEntries
                )
            case .calendar:
                EntryCalendarView(
                    data: data,
                    canEdit: !isBusy || app.isRefreshingEntries,
                    editor: calendarEditor,
                    edit: { app.send(.view(.editTapped($0, surface: .calendar))) }
                )
            case .invoice:
                InvoiceView(store: earnings, data: data, unlock: unlockInvoice)
            case .overview, .analysis, .daily:
                AnalyticsView(store: store, earnings: earnings, data: data, preferences: preferences, tab: tab)
            }
        }
    }
#endif
