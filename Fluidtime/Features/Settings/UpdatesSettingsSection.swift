import ComposableArchitecture
import SwiftUI

@ViewAction(for: UpdatesFeature.self)
struct UpdatesSettingsSection: View {
    let store: StoreOf<UpdatesFeature>

    var body: some View {
        Section {
            HStack(spacing: 10) {
                Image(nsImage: NSApplication.shared.applicationIconImage)
                    .resizable().frame(width: 38, height: 38).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(.fluidtime).font(.headline)
                    if let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String {
                        Text(version).font(.callout).foregroundStyle(.secondary)
                    }
                    if store.status.isAvailable, !store.status.canCheck {
                        Text(.settingsUpdaterBusy).font(.callout).foregroundStyle(.secondary)
                    }
                }
                Spacer()
                if store.status.isAvailable {
                    Button(.updatesCheckNow) { send(.check) }.disabled(!store.status.canCheck)
                } else {
                    Button(.updatesOpenReleases) { send(.openReleases) }
                }
            }
            if store.status.isAvailable {
                Toggle(.updatesAutomaticChecks, isOn: Binding(
                    get: { store.status.automaticallyChecks }, set: { send(.automaticChecksChanged($0)) }
                ))
                Toggle(.updatesAutomaticInstallation, isOn: Binding(
                    get: { store.status.automaticallyInstalls }, set: { send(.automaticInstallationChanged($0)) }
                ))
                .disabled(!store.status.automaticallyChecks)
            } else {
                Text(.updatesUnavailable).font(.callout).foregroundStyle(.secondary)
            }
        } footer: {
            if store.status.isAvailable, !store.status.automaticallyChecks {
                Text(.settingsRequireChecks)
            }
        }
        .task { await send(.watch).finish() }
    }
}
