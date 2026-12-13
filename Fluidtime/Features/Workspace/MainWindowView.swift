#if os(macOS)
    import ComposableArchitecture
    import SwiftUI

    @ViewAction(for: AppFeature.self)
    struct MainWindowView: View {
        @Bindable var store: StoreOf<AppFeature>
        @Environment(\.openSettings) private var openSettings

        var body: some View {
            content
                .sheet(item: $store.scope(state: \.destination?.splitEntry, action: \.destination.splitEntry)) {
                    SplitEntryView(store: $0)
                }
                .confirmationDialog($store.scope(state: \.destination?.deleteEntry, action: \.destination.deleteEntry))
                .focusedValue(\.workspaceStore, store)
                .environment(\.calendar, store.user?.calendar ?? .current)
                .environment(\.timeZone, store.user?.calendar.timeZone ?? .current)
        }

        @ViewBuilder
        private var content: some View {
            if store.isConnected {
                WorkspaceView(
                    store: store.scope(state: \.workspace, action: \.workspace),
                    app: store,
                    earnings: store.scope(state: \.earnings, action: \.earnings),
                    data: store.data,
                    preferences: store.preferences.workspace, scope: store.accountScope,
                    isBusy: store.isBusy || store.destination != nil,
                    unlockInvoice: { send(.unlockInvoice) },
                    header: { banners }
                )
            } else if store.isLoadingAccount {
                AccountLoadingView(showsProgress: store.showsProgress)
            } else if store.isConfigured || store.error != nil {
                accountUnavailable
            } else {
                ContentUnavailableView {
                    Label(.connectToSolidtime, systemImage: "clock")
                } description: {
                    Text(.connectYourSolidtimeAccountToTrackTimeFromTheMenuBar)
                } actions: {
                    Button(.settings) { showSettings() }.buttonStyle(.borderedProminent)
                }
                .safeAreaInset(edge: .bottom, spacing: 0) { errorBanner }
            }
        }

        private var accountUnavailable: some View {
            ContentUnavailableView {
                Label(.accountUnavailable, systemImage: "exclamationmark.triangle")
            } description: {
                Text(.accountUnavailableHelp)
            } actions: {
                Button(.settings) { showSettings() }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) { errorBanner }
        }

        private var banners: some View {
            VStack(spacing: 0) {
                errorBanner
                if let reminder = store.reminder {
                    HStack {
                        Label(reminder.message, systemImage: "clock.badge.exclamationmark")
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer()
                        Button(.stopTimer) { send(.stopTapped) }.disabled(store.isBusy || store.destination != nil)
                        Button(.reminderDismiss) { send(.dismissReminder) }
                    }.padding(12).background(.quaternary)
                }
            }
            .background(Color(nsColor: .windowBackgroundColor))
        }

        @ViewBuilder
        private var errorBanner: some View {
            if let error = store.error {
                Label(error, systemImage: "exclamationmark.triangle")
                    .font(.callout)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(.quaternary)
            }
        }

        private func showSettings() {
            openSettings()
            NSApplication.shared.activate(ignoringOtherApps: true)
            send(.settingsOpened)
        }
    }
#endif
