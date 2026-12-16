import ComposableArchitecture
import SwiftUI

struct WorkspaceToolbar: ToolbarContent {
    @Bindable var store: StoreOf<WorkspaceFeature>
    let app: StoreOf<AppFeature>
    let data: SessionData
    let preferences: WorkspacePreferences
    let isBusy: Bool
    let perform: (AppFeature.Action) -> Void

    var body: some ToolbarContent {
        if store.tab == .history {
            ToolbarItem {
                WorkspaceExportButton(store: store, data: data, lunchWindow: preferences.lunchWindow,
                                      isBusy: isBusy && !app.isRefreshingEntries)
                    .keyboardShortcut("e", modifiers: [.command, .shift])
            }
            ToolbarItem {
                AnalysisPeriodPicker(period: $store.history.period).disabled(app.hasModalDestination)
            }
        } else if [.overview, .analysis, .daily].contains(store.tab) {
            ToolbarItem { AnalysisPeriodPicker(period: $store.analysisPeriod) }
        }
        if #available(macOS 26, *) {
            ToolbarSpacer(.fixed)
        }
        ToolbarItem {
            Button { perform(.view(.refreshTapped)) } label: {
                Label(.refreshTimeEntries, systemImage: "arrow.clockwise")
            }
            .help(.refreshTimeEntries)
            .disabled(isBusy)
        }
    }
}
