import ComposableArchitecture
import Foundation

extension AppFeature {
    enum SettingsTab: Hashable,
        CaseIterable { case account, general, menuBar, shortcuts, tracking, schedule, reminders, earnings }

    @ObservableState
    struct State: Equatable {
        var settingsTab = SettingsTab.general
        var generalSettings = GeneralSettingsFeature.State()
        var workspace = WorkspaceFeature.State()
        var earnings = EarningsFeature.State()
        var data = SessionData()
        var connection: Connection?
        var preferences = AppPreferences()
        var instanceAddress = "https://app.solidtime.io"
        var apiKey = ""
        var description = ""
        var projectId = ""
        var error: String?
        var workID: UUID?
        var isRefreshingEntries = false
        var showsProgress = false
        var isMenuBarPresented = false
        var isSettingsWindowOpen = false
        var isMainWindowOpen = false
        var reminder: TimerReminder?
        var remindedEntryId: String?
        var remindedKinds: Set<TimerReminder> = []
        var lifecycle = Lifecycle.stopped
        @Presents var destination: Destination.State?

        var isBusy: Bool {
            lifecycle.isRestoring || workID != nil || destination?.editor?.isSaving == true
                || destination?.historyEditors?.editors.contains(where: \.isSaving) == true
        }

        var hasModalDestination: Bool {
            destination != nil && destination?.historyEditors == nil
        }

        var canChangeAccount: Bool {
            !isBusy && destination == nil
        }

        var isLoadingAccount: Bool {
            !isConnected && (lifecycle.isRestoring || workID != nil)
        }

        var isConfigured: Bool {
            connection != nil
        }

        var isConnected: Bool {
            connection != nil && data.user != nil
        }

        var theme: AppTheme {
            get { preferences.theme }
            set { preferences.theme = newValue }
        }

        var menuBarDisplay: MenuBarDisplay {
            get { preferences.menuBarDisplay }
            set { preferences.menuBarDisplay = newValue }
        }

        var menuBarUsesProjectColor: Bool {
            get { preferences.menuBarUsesProjectColor }
            set { preferences.menuBarUsesProjectColor = newValue }
        }

        var menuBarShowsClock: Bool {
            get { preferences.menuBarShowsClock }
            set { preferences.menuBarShowsClock = newValue }
        }

        var menuBarShowsSeconds: Bool {
            get { preferences.menuBarShowsSeconds }
            set { preferences.menuBarShowsSeconds = newValue }
        }

        var user: SolidtimeUser? {
            data.user
        }

        var memberships: [Membership] {
            data.memberships
        }

        var selectedMembershipId: String {
            data.selectedMembershipId
        }

        var availableProjects: [Project] {
            data.availableProjects
        }

        var active: TimeEntry? {
            data.active
        }

        var activeInAnotherOrganization: Bool {
            data.activeInAnotherOrganization
        }

        var recentEntries: [TimeEntry] {
            data.recentEntries
        }

        var lastSynced: Date? {
            data.lastSynced
        }
    }

    enum Lifecycle: Equatable {
        case stopped
        case restoring(UUID)
        case running(UUID)

        var isRestoring: Bool {
            if case .restoring = self {
                return true
            }
            return false
        }
    }
}
