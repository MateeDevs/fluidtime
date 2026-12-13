#if os(iOS)
    import ComposableArchitecture
    import SwiftUI

    /// A bottom tab bar in compact width and an adaptable sidebar in regular width, so iPad Split View and
    /// Slide Over fall back to the iPhone layout. The timer is always the first destination.
    @ViewAction(for: WorkspaceFeature.self)
    struct MobileWorkspaceView: View {
        @Bindable var store: StoreOf<WorkspaceFeature>
        let app: StoreOf<AppFeature>
        @Environment(\.horizontalSizeClass) private var sizeClass

        var body: some View {
            Group {
                if sizeClass == .compact {
                    compactTabs
                } else {
                    sidebarTabs
                }
            }
            .onChange(of: store.tab) {
                if app.isSettingsWindowOpen {
                    app.send(.interface(.settingsWindowOpenChanged(false)))
                }
            }
            .task(id: app.accountScope + (app.user?.timezone ?? "") + (app.user?.weekStart ?? "")) {
                await send(.appeared(app.accountScope, app.user?.calendar ?? .current)).finish()
            }
        }

        private var compactTabs: some View {
            TabView(selection: compactSelection) {
                workspaceTab(.timer)
                workspaceTab(.history)
                workspaceTab(.calendar)
                Tab(value: MobileTab.reports) {
                    MobileWorkspacePage(store: store, app: app, tab: currentReport, reportTabs: MobileTab.reportTabs)
                } label: {
                    Label(.workspaceReports, systemImage: "chart.bar")
                }
                settingsTab
            }
        }

        private var sidebarTabs: some View {
            TabView(selection: selection) {
                workspaceTab(.timer)
                TabSection {
                    ForEach([WorkspaceFeature.Tab.overview, .history, .calendar]) { workspaceTab($0) }
                } header: {
                    Text(.settingsWorkspace)
                }
                TabSection {
                    ForEach([WorkspaceFeature.Tab.analysis, .daily, .invoice]) { workspaceTab($0) }
                } header: {
                    Text(.workspaceReports)
                }
                settingsTab
            }
            .tabViewStyle(.sidebarAdaptable)
        }

        private func workspaceTab(_ tab: WorkspaceFeature.Tab) -> some TabContent<MobileTab> {
            Tab(value: MobileTab.workspace(tab)) {
                MobileWorkspacePage(store: store, app: app, tab: tab)
            } label: {
                Label(tab.title, systemImage: tab.symbol)
            }
        }

        private var settingsTab: some TabContent<MobileTab> {
            Tab(value: MobileTab.settings) {
                MobileSettingsView(store: app)
            } label: {
                Label(.settings, systemImage: "gearshape")
            }
        }

        private var currentReport: WorkspaceFeature.Tab {
            let tab = store.tab ?? .timer
            return MobileTab.reportTabs.contains(tab) ? tab : .overview
        }

        private var selection: Binding<MobileTab> {
            Binding(get: {
                app.isSettingsWindowOpen ? .settings : .workspace(store.tab ?? .timer)
            }, set: select)
        }

        private var compactSelection: Binding<MobileTab> {
            Binding(get: {
                guard !app.isSettingsWindowOpen else { return .settings }
                let tab = store.tab ?? .timer
                return MobileTab.reportTabs.contains(tab) ? .reports : .workspace(tab)
            }, set: select)
        }

        private func select(_ value: MobileTab) {
            let showsSettings = value == .settings
            if app.isSettingsWindowOpen != showsSettings {
                app.send(.interface(.settingsWindowOpenChanged(showsSettings)))
            }
            switch value {
            case let .workspace(tab) where tab != store.tab:
                store.tab = tab
            case .reports where store.tab != currentReport:
                store.tab = currentReport
            default:
                break
            }
        }
    }
#endif
