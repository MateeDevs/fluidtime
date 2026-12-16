import AppKit
import ComposableArchitecture
@testable import FluidtimeCore

extension ReviewPreviewFixtures {
    func accountCases() -> [ReviewPreviewCase] {
        var cases = [
            preview("settings-account-connected", .settings(.account)),
            ReviewPreviewCase("settings-account-disconnected", .settings(.account), state: AppFeature.State()),
            preview("settings-account-key-entered", .settings(.account)) { $0.apiKey = "fictional-preview-key" },
            preview("settings-account-connecting", .settings(.account)) {
                $0.apiKey = "fictional-preview-key"; $0.workID = UUID(0); $0.showsProgress = true
            },
            preview("settings-account-error", .settings(.account)) {
                $0.error = "Couldn't connect to Solidtime. Check your address and API key, then try again."
            },
            preview("settings-account-disconnect-confirmation", .settings(.account)) {
                $0.destination = .disconnect(AppFeature.disconnectConfirmation())
            }
        ]
        var dark = preview("settings-account-dark", .settings(.account))
        dark.dark = true
        cases.append(dark)
        return cases
    }

    func trackingCases() -> [ReviewPreviewCase] {
        [
            preview("settings-tracking", .settings(.tracking)),
            ReviewPreviewCase("settings-tracking-disconnected", .settings(.tracking), state: AppFeature.State()),
            preview("settings-tracking-updating", .settings(.tracking)) { $0.workID = UUID(0); $0.showsProgress = true
            },
            preview("settings-tracking-error", .settings(.tracking)) {
                $0.error = "Couldn't load your organization. Refresh your entries to try again."
            }
        ]
    }

    func menuSettingsCases() -> [ReviewPreviewCase] {
        [
            preview("settings-shortcuts", .settings(.shortcuts)),
            preview("settings-reminders", .settings(.reminders)),
            preview("settings-reminders-enabled", .settings(.reminders)) {
                $0.preferences.workspace.idleReminderMinutes = 10
                $0.preferences.workspace.longTimerReminderHours = 3
            }
        ] + MenuBarDisplay.allCases.map { display in
            preview("settings-menubar-\(display.rawValue)", .settings(.menuBar)) {
                $0.preferences.menuBarDisplay = display
            }
        }
    }

    func generalCases() -> [ReviewPreviewCase] {
        var search = preview("settings-search", .settings(.general))
        search.settingsSearch = String(localized: .calendarTitle)
        var empty = preview("settings-search-empty", .settings(.general))
        empty.settingsSearch = "xyz"
        var dark = preview("settings-theme-dark", .settings(.general)) { $0.theme = .dark }
        dark.dark = true
        return [
            dark, search, empty,
            preview("settings-theme-light", .settings(.general)) { $0.theme = .light },
            preview("settings-general", .settings(.general)),
            preview("settings-general-enabled", .settings(.general)) { $0.generalSettings.status = .enabled },
            preview("settings-general-approval", .settings(.general)) { $0.generalSettings.status = .requiresApproval },
            preview("settings-general-unavailable", .settings(.general)) { $0.generalSettings.status = .unavailable },
            preview("settings-general-updating", .settings(.general)) {
                $0.generalSettings.requestedEnabled = true; $0.generalSettings.showsProgress = true
            },
            preview("settings-general-error", .settings(.general)) {
                $0.generalSettings.error = String(localized: .loginItemUpdateFailed)
            },
            preview("settings-updates-unavailable", .settings(.general)) {
                $0.generalSettings.updates.status = UpdateStatus()
            },
            preview("settings-checks-off", .settings(.general)) {
                $0.generalSettings.updates.status = UpdateStatus(isAvailable: true, canCheck: true)
            },
            preview("settings-updates-checking", .settings(.general)) {
                $0.generalSettings.updates.status = UpdateStatus(
                    isAvailable: true,
                    canCheck: false,
                    automaticallyChecks: true
                )
            },
            preview("settings-updates-auto-install", .settings(.general)) {
                $0.generalSettings.updates.status = UpdateStatus(isAvailable: true, canCheck: true,
                                                                 automaticallyChecks: true, automaticallyInstalls: true)
            }
        ]
    }

    func generalBottomCases() -> [ReviewPreviewCase] {
        generalCases()
            .filter { ["settings-general", "settings-general-approval", "settings-general-error"].contains($0.name) }
            .map { original in
                var item = ReviewPreviewCase(original.name + "-bottom", original.screen, state: original.state)
                item.scroll = 1
                return item
            }
    }

    func workspaceSettingsCases() -> [ReviewPreviewCase] {
        var bottom = preview("settings-workspace-bottom", .settings(.schedule))
        bottom.scroll = 1
        return [
            preview("settings-workspace", .settings(.schedule)), bottom,
            preview("settings-workspace-weekdays", .settings(.schedule)) {
                $0.preferences.workspace.calendarWeekdaysOnly = true
            },
            preview("settings-workspace-targets-off", .settings(.schedule)) {
                $0.preferences.workspace.dailyGoalHours = 0; $0.preferences.workspace.weeklyGoalHours = 0
            },
            preview("settings-workspace-custom-lunch", .settings(.schedule)) {
                $0.preferences.workspace.lunchWindow = LunchWindow(startMinute: 12 * 60, endMinute: 14 * 60)
            }
        ]
    }

    func rateSettingsCases() -> [ReviewPreviewCase] {
        [
            preview("settings-earnings-locked", .settings(.earnings)),
            ReviewPreviewCase("settings-earnings-disconnected", .settings(.earnings), state: AppFeature.State()),
            preview("settings-earnings-verifying", .settings(.earnings)) {
                $0.earnings.pendingSurface = .settings; $0.earnings.operation = UUID(0); $0.earnings
                    .showsProgress = true
            },
            preview("settings-earnings-auth-error", .settings(.earnings)) {
                $0.earnings.error = String(localized: .earningsTouchIdFailed)
            },
            preview("settings-earnings-unlocked", .settings(.earnings)) { unlocked(&$0, surface: .settings) },
            preview("settings-earnings-unsaved", .settings(.earnings)) {
                unlocked(&$0, surface: .settings); $0.earnings.settings?.hourlyRate = 30
            },
            preview("settings-earnings-saving", .settings(.earnings)) {
                unlocked(&$0, surface: .settings); $0.earnings.operation = UUID(0); $0.earnings.showsProgress = true
            },
            preview("settings-earnings-save-error", .settings(.earnings)) {
                unlocked(&$0, surface: .settings); $0.earnings.settings?.hourlyRate = 30
                $0.earnings.error = String(localized: .earningsSaveFailed)
            },
            preview("settings-earnings-invalid", .settings(.earnings)) {
                unlocked(&$0, surface: .settings); $0.earnings.settings?.hourlyRate = -25
                $0.earnings.error = String(localized: .earningsValidRate)
            }
        ].map { item in
            var item = item
            item.state.preferences.workspace.earningsEnabled = true
            return item
        }
    }
}
