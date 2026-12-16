import ComposableArchitecture
import SwiftUI

@ViewAction(for: AppFeature.self)
struct MenuBarView: View {
    let store: StoreOf<AppFeature>
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        VStack(spacing: 0) {
            header
            if store.isConnected {
                TimerTrackerView(store: store)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                totals
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(.quaternary.opacity(0.45))
            }
            errorBanner
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if store.isLoadingAccount {
                        AccountLoadingView(showsProgress: store.showsProgress)
                    } else if !store.isConnected, store.isConfigured || store.error != nil {
                        Text(.accountUnavailable).font(.headline)
                    } else if !store.isConnected {
                        welcome
                    } else {
                        if !store.pinnedPresets.isEmpty {
                            PinnedTasksView(store: store)
                        }
                        RecentEntriesView(store: store)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
            }
            .scrollBounceBehavior(.basedOnSize)
            .frame(maxHeight: .infinity)
            Divider()
            footer
        }
        .frame(width: 420, height: store.isConnected ? 620 : (store.error == nil ? 220 : 420))
        .environment(\.calendar, store.user?.calendar ?? .current)
        .environment(\.timeZone, store.user?.calendar.timeZone ?? .current)
    }

    private var header: some View {
        HStack(spacing: 12) {
            if store.isConnected {
                TrackerStatus(isRunning: store.active != nil)
            } else {
                Text(.fluidtime).font(.headline)
            }
            Spacer()
            if let entry = store.active, store.isConnected, !store.activeInAnotherOrganization {
                TrackerPinButton(store: store, entry: entry)
            }
            Button { send(.openMainWindow) } label: {
                Label(.workspaceOpenWindow, systemImage: "macwindow")
                    .labelStyle(.iconOnly)
                    .frame(width: 28, height: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .help(.workspaceOpenWindow)
        }
        .padding(.leading, 16)
        .padding(.trailing, 10)
        .padding(.vertical, 6)
    }

    private var welcome: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(.accountSetupHelp)
                .foregroundStyle(.secondary)
            Button(.connectToSolidtime) { showSettings() }
                .buttonStyle(.borderedProminent)
        }
        .padding(.vertical, 8)
    }

    private var totals: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let totals = store.data.totals(at: context.date)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 12) {
                    totalCell(.today, value: totals.today)
                    Divider()
                    totalCell(.thisWeek, value: totals.week)
                }
                .fixedSize(horizontal: false, vertical: true)
                WorkFinishCaption(data: store.data, targetHours: store.preferences.workspace.dailyGoalHours,
                                  tracked: totals.today, now: context.date)
            }
        }
        .help(
            .yourWorkTimeInTheSelectedOrganizationIncludingYourRunningTimerUsesYourSolidtimeTimeZoneAndWeekStart
        )
    }

    private func totalCell(_ title: LocalizedStringResource, value: TimeInterval) -> some View {
        HStack(spacing: 6) {
            Text(title).font(.callout).foregroundStyle(.secondary)
            Spacer(minLength: 0)
            Text(store.lastSynced == nil ? String(localized: .durationUnavailable) : TrackedTime.clock(value))
                .font(.system(.headline, design: .rounded).monospacedDigit())
                .fixedSize()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var footer: some View {
        HStack(spacing: 8) {
            if store.showsProgress {
                ProgressView().controlSize(.small).accessibilityLabel(.updatingSolidtime)
            }
            Button {
                send(.refreshTapped)
            } label: {
                Image(systemName: "arrow.clockwise").frame(width: 24, height: 24)
            }
            .help(.refreshTimeEntries)
            .accessibilityLabel(.refreshTimeEntries)
            .disabled(store.isBusy || !store.isConfigured)
            Button {
                send(.openInstanceTapped)
            } label: {
                Image(systemName: "arrow.up.right.square").frame(width: 24, height: 24)
            }
            .help(.menuBarWebsite)
            .accessibilityLabel(.menuBarWebsite)
            Button {
                showSettings()
            } label: {
                Image(systemName: "gearshape").frame(width: 24, height: 24)
            }
            .help(.settings)
            .accessibilityLabel(.settings)
            Spacer()
            Button(.menuBarQuit) { send(.quitTapped) }
                .keyboardShortcut("q")
                .help(.quitHelp)
                .accessibilityHint(.quitHelp)
        }
        .buttonStyle(.borderless)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    func showSettings() {
        openSettings()
        NSApplication.shared.activate(ignoringOtherApps: true)
        send(.settingsOpened)
    }
}
