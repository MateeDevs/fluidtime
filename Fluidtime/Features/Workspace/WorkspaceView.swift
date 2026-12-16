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
    @ViewBuilder let header: (@escaping () -> Void) -> Header
    @FocusState private var sidebarFocused: Bool

    @State private var pendingAction: AppFeature.Action?
    @State private var timeStatus = TimeInputStatus.valid

    var body: some View {
        workspace
            .focusedValue(\.workspaceAction, commandTarget)
            .onPreferenceChange(TimeInputStatus.self) { timeStatus = $0 }
            .alert(Text(.historyDiscardTitle), isPresented: Binding(
                get: { pendingAction != nil },
                set: { if !$0 { pendingAction = nil } }
            ), presenting: pendingAction) { action in
                Button(.historyDiscardContinue, role: .destructive) { continueAction(action) }
                Button(.cancel, role: .cancel) {}
            } message: { _ in
                Text(.historyDiscardMessage)
            }
            .defaultFocus($sidebarFocused, true)
            .task(id: scope + (data.user?.timezone ?? "") + (data.user?.weekStart ?? "")) {
                await send(.appeared(scope, data.user?.calendar ?? .current)).finish()
            }
    }

    private var commandTarget: WorkspaceActionKey? {
        guard !app.hasModalDestination else { return nil }
        return WorkspaceActionKey(send: { action in perform(action) })
    }

    private var workspace: some View {
        NavigationSplitView(columnVisibility: $store.columnVisibility) {
            sidebar
        } detail: {
            VStack(spacing: 0) {
                header { perform(.view(.stopTapped)) }.fixedSize(horizontal: false, vertical: true)
                page(store.tab ?? .timer)
                    .id(scope)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .toolbar {
                WorkspaceToolbar(
                    store: store,
                    app: app,
                    data: data,
                    preferences: preferences,
                    isBusy: isBusy,
                    perform: perform
                )
            }
            .navigationTitle(Text((store.tab ?? .timer).title))
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
        }
    }

    private func perform(_ action: AppFeature.Action) {
        guard let history = app.destination?.historyEditors else {
            app.send(action)
            return
        }
        switch action {
        case .workspace(.view(.pinTapped)), .workspace(.view(.find)), .view(.openInstanceTapped):
            app.send(action)
            return
        default: break
        }
        if timeStatus != .valid || history.editors.contains(where: { $0.draft != EntryDraft(entry: $0.entry) }) {
            pendingAction = action
        } else {
            continueAction(action)
        }
    }

    private func continueAction(_ action: AppFeature.Action) {
        guard app.destination?.historyEditors != nil, !app.isBusy else { return }
        app.send(.destination(.dismiss))
        app.send(action)
    }

    private var sidebar: some View {
        List(selection: Binding(get: { store.tab }, set: { tab in
            guard tab != store.tab else { return }
            perform(.workspace(.view(.binding(.set(\.tab, tab)))))
        })) {
            WorkspaceSidebarTimer(store: app, perform: perform)
                .tag(WorkspaceFeature.Tab.timer)
            destinations(.settingsWorkspace, tabs: [.overview, .history, .calendar])
            destinations(.workspaceReports, tabs: [.analysis, .daily, .invoice])
        }
        .listStyle(.sidebar)
        .focused($sidebarFocused)
        .safeAreaInset(edge: .bottom, spacing: 0) { WorkspaceAccountFooter(store: app) }
        .navigationTitle(Text(.fluidtime))
        .navigationSplitViewColumnWidth(min: 180, ideal: 210, max: 320)
    }

    @ViewBuilder
    private func destinations(_ title: LocalizedStringResource, tabs: [WorkspaceFeature.Tab]) -> some View {
        SidebarHeading(title: title)
        ForEach(tabs) { tab in
            NavigationLink(value: tab) {
                HStack(spacing: 9) {
                    tab.icon
                    Text(tab.title).fontWeight(store.tab == tab ? .semibold : .regular)
                }
                .padding(.vertical, 4)
            }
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
                perform: perform,
                app: app,
                data: data,
                preferences: preferences,
                isBusy: isBusy && !app.isRefreshingEntries
            )
        case .calendar:
            EntryCalendarView(
                app: app,
                lunchWindow: preferences.lunchWindow,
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

extension WorkspaceFeature.Tab {
    var icon: SidebarIcon {
        switch self {
        case .timer: SidebarIcon(symbol: "timer", color: .orange)
        case .overview: SidebarIcon(symbol: "chart.bar.fill", color: .blue)
        case .history: SidebarIcon(symbol: "list.bullet", color: .indigo)
        case .calendar: SidebarIcon(symbol: "calendar", color: .red)
        case .analysis: SidebarIcon(symbol: "chart.xyaxis.line", color: .purple)
        case .daily: SidebarIcon(symbol: "calendar.day.timeline.left", color: .teal)
        case .invoice: SidebarIcon(symbol: "doc.text", color: .green)
        }
    }
}
