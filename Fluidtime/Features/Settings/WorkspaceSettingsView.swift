import ComposableArchitecture
import SwiftUI

@ViewAction(for: AppFeature.self)
struct WorkspaceSettingsView: View {
    @Bindable var store: StoreOf<AppFeature>

    var body: some View {
        Form {
            if store.settingsTab == .reminders {
                reminders
            } else {
                schedule
            }
        }.formStyle(.grouped)
    }

    @ViewBuilder private var schedule: some View {
        Section {
            TextField(String(localized: .goalsDailyHours), value: preference(\.dailyGoalHours), format: .number)
            TextField(String(localized: .goalsWeeklyHours), value: preference(\.weeklyGoalHours), format: .number)
            TextField(String(localized: .goalsMonthlyHours), value: preference(\.monthlyGoalHours),
                      format: .number, prompt: Text(.goalsAutomatic))
        } header: {
            Text(.goalsTitle)
        } footer: {
            Text(.goalsHelp)
        }
        Section(.calendarTitle) {
            Picker(.calendarDaysPerWeek, selection: preference(\.calendarWeekdaysOnly)) {
                Text(5, format: .number).tag(true)
                Text(7, format: .number).tag(false)
            }
        }
        LunchSettingsSection(window: preference(\.lunchWindow), calendar: store.user?.calendar ?? .current)
    }

    @ViewBuilder private var reminders: some View {
        Section {
            reminder(.reminderIdleMinutes, value: preference(\.idleReminderMinutes), maximum: 120, step: 5)
            reminder(.reminderLongHours, value: preference(\.longTimerReminderHours), maximum: 24, step: 1)
        } footer: {
            Text(.reminderHelp)
        }
        Section {
            Toggle(.feedbackShowConfirmations, isOn: preference(\.timerFeedback))
        }
    }

    private func reminder(_ title: LocalizedStringResource, value: Binding<Int>, maximum: Int, step: Int) -> some View {
        let amount = value.wrappedValue == 0 ? Text(.reminderOff) : Text(value.wrappedValue, format: .number)
        return LabeledContent {
            amount.monospacedDigit()
            Stepper(value: value, in: 0 ... maximum, step: step) { Text(title) }
                .labelsHidden()
                .accessibilityValue(amount)
        } label: { Text(title) }
    }

    private func preference<Value>(_ keyPath: WritableKeyPath<WorkspacePreferences, Value>) -> Binding<Value> {
        Binding(get: { store.preferences.workspace[keyPath: keyPath] }, set: { value in
            var options = store.preferences.workspace
            options[keyPath: keyPath] = value
            send(.workspacePreferencesChanged(options))
        })
    }
}
