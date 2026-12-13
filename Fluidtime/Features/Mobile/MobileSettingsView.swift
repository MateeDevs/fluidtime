#if os(iOS)
    import ComposableArchitecture
    import SwiftUI

    /// Settings in a navigation stack. Launch at login, menu bar, global shortcuts, and Sparkle updates are
    /// macOS features and aren't shown here.
    struct MobileSettingsView: View {
        @Bindable var store: StoreOf<AppFeature>

        var body: some View {
            NavigationStack {
                MobileSettingsList(store: store)
            }
        }
    }

    struct MobileSettingsList: View {
        @Bindable var store: StoreOf<AppFeature>

        var body: some View {
            List {
                Section {
                    link(.tracking, systemImage: "timer") { TrackingSettingsView(store: store) }
                    link(.settingsWorkspace, systemImage: "rectangle.3.group") { WorkspaceSettingsView(store: store) }
                    link(.workspaceEarnings, systemImage: "banknote") { EarningsSettingsView(store: store) }
                }
                Section {
                    link(.account, systemImage: "person.crop.circle") { AccountSettingsView(store: store) }
                } footer: {
                    if let user = store.user {
                        Text(.connectedAs(user.name))
                    }
                }
            }
            .navigationTitle(Text(.settings))
            .confirmationDialog($store.scope(state: \.destination?.disconnect, action: \.destination.disconnect))
        }

        private func link(
            _ title: LocalizedStringResource, systemImage: String, @ViewBuilder destination: () -> some View
        ) -> some View {
            NavigationLink {
                destination()
                    .navigationTitle(Text(title))
                    .navigationBarTitleDisplayMode(.inline)
            } label: {
                Label(title, systemImage: systemImage)
            }
        }
    }
#endif
