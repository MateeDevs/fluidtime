#if os(iOS)
    import ComposableArchitecture
    import SwiftUI

    @ViewAction(for: AppFeature.self)
    struct MobileRootView: View {
        @Bindable var store: StoreOf<AppFeature>

        private var sheetEditor: StoreOf<EntryEditorFeature>? {
            guard store.destination?.editor?.surface == .sheet else { return nil }
            return store.scope(state: \.destination?.editor, action: \.destination.editor)
        }

        var body: some View {
            Group {
                content
                    .confirmationDialog(
                        $store.scope(state: \.destination?.deleteEntry, action: \.destination.deleteEntry)
                    )
            }
            .sheet(item: $store.scope(state: \.destination?.splitEntry, action: \.destination.splitEntry)) {
                SplitEntryView(store: $0)
            }
            .sheet(isPresented: Binding(get: { sheetEditor != nil }, set: { presented in
                if !presented, let sheetEditor, !sheetEditor.isSaving {
                    sheetEditor.send(.view(.cancelTapped))
                }
            })) {
                if let sheetEditor {
                    MobileEntryEditorView(store: sheetEditor)
                }
            }
            .sensoryFeedback(trigger: store.active?.id) { previous, current in
                guard store.preferences.workspace.timerFeedback, previous != current else { return nil }
                return current == nil ? .stop : .start
            }
            .focusedSceneValue(\.workspaceStore, store)
            .environment(\.calendar, store.user?.calendar ?? .current)
            .environment(\.timeZone, store.user?.calendar.timeZone ?? .current)
        }

        @ViewBuilder
        private var content: some View {
            if store.isConnected {
                MobileWorkspaceView(store: store.scope(state: \.workspace, action: \.workspace), app: store)
            } else if store.isLoadingAccount {
                AccountLoadingView(showsProgress: store.showsProgress)
            } else {
                MobileConnectView(store: store)
            }
        }
    }

    /// Shown before an account is connected, or when the saved account can't be loaded.
    struct MobileConnectView: View {
        @Bindable var store: StoreOf<AppFeature>

        var body: some View {
            NavigationStack {
                Group {
                    if store.isConfigured || store.error != nil {
                        ContentUnavailableView {
                            Label(.accountUnavailable, systemImage: "exclamationmark.triangle")
                        } description: {
                            Text(.accountUnavailableHelp)
                        } actions: {
                            NavigationLink { MobileSettingsList(store: store) } label: { Text(.settings) }
                                .buttonStyle(.borderedProminent)
                        }
                    } else {
                        ContentUnavailableView {
                            Label(.connectToSolidtime, systemImage: "clock")
                        } description: {
                            Text(.connectYourSolidtimeAccountToTrackTimeFromTheMenuBar)
                        } actions: {
                            NavigationLink {
                                AccountSettingsView(store: store).navigationTitle(Text(.account))
                            } label: { Text(.connect) }
                                .buttonStyle(.borderedProminent)
                        }
                    }
                }
                .safeAreaInset(edge: .bottom, spacing: 0) { MobileBanners(store: store) }
                .navigationTitle(Text(.fluidtime))
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        NavigationLink { MobileSettingsList(store: store) } label: {
                            Label(.settings, systemImage: "gearshape")
                        }
                    }
                }
            }
        }
    }
#endif
