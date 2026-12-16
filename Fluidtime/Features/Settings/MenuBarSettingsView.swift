import ComposableArchitecture
import KeyboardShortcuts
import SwiftUI

@ViewAction(for: AppFeature.self)
struct MenuBarSettingsView: View {
    @Bindable var store: StoreOf<AppFeature>

    var body: some View {
        let iconOnly = store.menuBarDisplay == .indicator || store.menuBarDisplay == .clock
        Form {
            Section {
                Picker(.display, selection: Binding(
                    get: { store.menuBarDisplay == .indicator ? .clock : store.menuBarDisplay },
                    set: { send(.binding(.set(\.menuBarDisplay, $0))) }
                )) {
                    Text(.runningTimer).tag(MenuBarDisplay.elapsed)
                    Text(.todaysTotal).tag(MenuBarDisplay.today)
                    Text(.thisWeeksTotal).tag(MenuBarDisplay.week)
                    Text(.clockOnly).tag(MenuBarDisplay.clock)
                }
                if !iconOnly {
                    Toggle(.showSeconds, isOn: $store.menuBarShowsSeconds)
                    Toggle(.menuBarShowClock, isOn: $store.menuBarShowsClock)
                }
                Toggle(.menuBarProjectColor, isOn: $store.menuBarUsesProjectColor)
            } footer: {
                if store.menuBarDisplay == .today || store.menuBarDisplay == .week {
                    Text(.menuBarTotalsHelp)
                }
            }
        }
        .formStyle(.grouped)
    }
}

struct ShortcutSettingsView: View {
    var body: some View {
        Form {
            Section(.keyboardShortcut) {
                LabeledContent {
                    KeyboardShortcuts.Recorder(for: .openFluidtime)
                        .keyboardShortcutsConflictPolicy(.init(systemShortcut: .block))
                        .accessibilityLabel(.showOrHideFluidtime)
                } label: {
                    Text(.showOrHideFluidtime)
                }
                LabeledContent {
                    KeyboardShortcuts.Recorder(for: .toggleFluidtimeTimer)
                        .keyboardShortcutsConflictPolicy(.init(systemShortcut: .block))
                        .accessibilityLabel(.shortcutToggleTimer)
                } label: {
                    Text(.shortcutToggleTimer)
                    Text(.shortcutTimerHelp)
                }
                Button(.restoreDefault) {
                    KeyboardShortcuts.reset(.openFluidtime)
                    KeyboardShortcuts.reset(.toggleFluidtimeTimer)
                }
            }
        }
        .formStyle(.grouped)
    }
}
