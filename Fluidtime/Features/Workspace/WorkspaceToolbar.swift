#if os(macOS)
    import ComposableArchitecture
    import SwiftUI

    struct WorkspaceToolbar: ToolbarContent {
        @Bindable var store: StoreOf<WorkspaceFeature>
        let app: StoreOf<AppFeature>
        let data: SessionData
        let preferences: WorkspacePreferences
        let isBusy: Bool
        @FocusState private var searchFocused: Bool
        @State private var filtersPresented = false

        var body: some ToolbarContent {
            if store.tab == .history {
                ToolbarItem {
                    HStack(spacing: 4) {
                        Image(systemName: "magnifyingglass").foregroundStyle(.secondary).accessibilityHidden(true)
                        TextField(String(localized: .historySearch), text: $store.history.search)
                            .textFieldStyle(.plain)
                            .focused($searchFocused)
                            .task(id: store.searchFocusRequest) {
                                if store.searchFocusRequest > 0 {
                                    searchFocused = true
                                }
                            }
                    }
                    .frame(minWidth: 96, idealWidth: 150, maxWidth: 190)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .disabled(app.destination != nil)
                }
                if #available(macOS 26, *) {
                    ToolbarSpacer(.fixed)
                }
                ToolbarItem {
                    Button { filtersPresented.toggle() } label: {
                        Label(
                            .historyFilters,
                            systemImage: store.history.projectId != "all" || store.history.billability != .all
                                ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease"
                        )
                    }
                    .help(.historyFilters)
                    .disabled(app.destination != nil)
                    .popover(isPresented: $filtersPresented) {
                        HistoryFilterControls(store: store, projects: data.projects)
                    }
                }
                ToolbarItem {
                    WorkspaceExportButton(store: store, data: data, lunchWindow: preferences.lunchWindow,
                                          isBusy: isBusy && !app.isRefreshingEntries)
                        .keyboardShortcut("e", modifiers: [.command, .shift])
                }
                ToolbarItem {
                    AnalysisPeriodPicker(period: $store.history.period).disabled(app.destination != nil)
                }
            } else if [.overview, .analysis, .daily].contains(store.tab) {
                ToolbarItem { AnalysisPeriodPicker(period: $store.analysisPeriod) }
            }
            if #available(macOS 26, *) {
                ToolbarSpacer(.fixed)
            }
            ToolbarItem {
                Button { app.send(.view(.refreshTapped)) } label: {
                    Label(.refreshTimeEntries, systemImage: "arrow.clockwise")
                }
                .help(.refreshTimeEntries)
                .disabled(isBusy)
            }
        }
    }
#endif
