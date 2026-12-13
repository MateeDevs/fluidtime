#if os(macOS)
    import ComposableArchitecture
    import SwiftUI

    @ViewAction(for: AppFeature.self)
    struct SettingsView: View {
        @Bindable var store: StoreOf<AppFeature>

        var body: some View {
            TabView(selection: $store.settingsTab) {
                GeneralSettingsView(
                    store: store.scope(state: \.generalSettings, action: \.generalSettings)
                )
                .tag(AppFeature.SettingsTab.general)
                .tabItem { Label(.general, systemImage: "gearshape") }
                TrackingSettingsView(store: store)
                    .tag(AppFeature.SettingsTab.tracking)
                    .tabItem { Label(.tracking, systemImage: "timer") }
                WorkspaceSettingsView(store: store)
                    .tag(AppFeature.SettingsTab.workspace)
                    .tabItem { Label(.settingsWorkspace, systemImage: "macwindow") }
                EarningsSettingsView(store: store)
                    .tag(AppFeature.SettingsTab.earnings)
                    .tabItem { Label(.workspaceEarnings, systemImage: "banknote") }
                MenuBarSettingsView(store: store)
                    .tag(AppFeature.SettingsTab.menuBar)
                    .tabItem { Label(.menuBar, systemImage: "menubar.rectangle") }
                AccountSettingsView(store: store)
                    .tag(AppFeature.SettingsTab.account)
                    .tabItem { Label(.account, systemImage: "person.crop.circle") }
            }
            .frame(width: 600, height: 460)
            .background {
                SettingsWindowObserver(store: store)
            }
            .confirmationDialog($store.scope(state: \.destination?.disconnect, action: \.destination.disconnect))
        }
    }
#endif
