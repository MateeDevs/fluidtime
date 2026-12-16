import ComposableArchitecture
import SwiftUI

@ViewAction(for: AppFeature.self)
struct AccountSettingsView: View {
    @Bindable var store: StoreOf<AppFeature>

    var body: some View {
        let needsKey = store.apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        Form {
            Section {
                TextField(
                    .instanceAddress, text: $store.instanceAddress,
                    prompt: Text(.httpsAppSolidtimeIo)
                )
                .autocorrectionDisabled()
                .disabled(!store.canChangeAccount)
                SecureField(.apiKey, text: $store.apiKey, prompt: Text(.enterYourApiKey))
                    .autocorrectionDisabled()
                    .disabled(!store.canChangeAccount)
                if let error = store.error {
                    Label(error, systemImage: "exclamationmark.triangle")
                        .font(.callout)
                        .fixedSize(horizontal: false, vertical: true)
                }
                HStack {
                    Button {
                        send(.openInstanceTapped)
                    } label: {
                        Label(.openSolidtime, systemImage: "arrow.up.right.square")
                    }
                    Spacer()
                    if store.showsProgress {
                        ProgressView().controlSize(.small).accessibilityLabel(.updatingSolidtime)
                    }
                    Button(store.isConnected ? .updateConnection : .connect) {
                        send(.connectTapped)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(needsKey || !store.canChangeAccount)
                }
            } footer: {
                if let reason = store.accountSettingsLockReason {
                    Text(reason)
                } else if needsKey, store.isConfigured {
                    Text(.settingsReplaceKey)
                } else if needsKey {
                    Text(.settingsConnectKey)
                } else {
                    Text(.settingsKeyStorage)
                }
            }

            if store.isConfigured {
                Section {
                    Button(.disconnect, role: .destructive) { send(.disconnectTapped) }
                        .disabled(!store.canChangeAccount)
                }
            }
        }
        .formStyle(.grouped)
    }
}

extension AppFeature.State {
    var accountSettingsLockReason: LocalizedStringResource? {
        guard !canChangeAccount else { return nil }
        if lifecycle.isRestoring { return .accountLoading }
        switch destination {
        case .editor, .historyEditors, .splitEntry: return .settingsFinishEditing
        case .disconnect, .deleteEntry: return .settingsFinishConfirmation
        case nil: return showsProgress ? .settingsWaitForSolidtime : nil
        }
    }
}
