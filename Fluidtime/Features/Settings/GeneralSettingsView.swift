import ComposableArchitecture
import SwiftUI

@ViewAction(for: AppFeature.self)
struct GeneralSettingsView: View {
    @Bindable var store: StoreOf<AppFeature>

    var body: some View {
        GeneralSettingsForm(store: store.scope(state: \.generalSettings, action: \.generalSettings),
                            theme: $store.theme)
    }
}

@ViewAction(for: GeneralSettingsFeature.self)
private struct GeneralSettingsForm: View {
    let store: StoreOf<GeneralSettingsFeature>
    @Binding var theme: AppTheme

    var body: some View {
        Form {
            UpdatesSettingsSection(store: store.scope(state: \.updates, action: \.updates))
            Section {
                ThemePicker(selection: $theme)
            } header: {
                Text(.themeAppearance)
            }
            Section {
                Toggle(.launchAtLogin, isOn: Binding(
                    get: { store.launchAtLogin },
                    set: { send(.launchAtLoginChanged($0)) }
                ))
                .disabled(store.status == nil || store.status == .unavailable || store.isUpdating)
                if store.showsProgress {
                    HStack {
                        ProgressView().controlSize(.small).accessibilityHidden(true)
                        Text(.updatingLaunchAtLogin).font(.callout).foregroundStyle(.secondary)
                    }
                } else if store.status == nil {
                    Text(.settingsLoginPending).font(.callout).foregroundStyle(.secondary)
                } else if store.status == .requiresApproval {
                    Text(.loginItemApprovalHelp).font(.callout).foregroundStyle(.secondary)
                    Button(.openLoginItemsSettings) { send(.openLoginItemsSettingsTapped) }
                } else if store.status == .unavailable {
                    Text(.loginItemUnavailable).font(.callout).foregroundStyle(.secondary)
                }
                if let error = store.error {
                    Label(error, systemImage: "exclamationmark.triangle")
                        .font(.callout).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .formStyle(.grouped)
        .task { await send(.appeared).finish() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            send(.applicationBecameActive)
        }
    }
}
