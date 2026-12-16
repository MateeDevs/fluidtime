import Foundation

enum AppTheme: String, CaseIterable, Sendable {
    case auto, light, dark
}

struct AppPreferences: Equatable, Sendable {
    var instance = "https://app.solidtime.io"
    var membershipId = ""
    var theme = AppTheme.auto
    var menuBarDisplay = MenuBarDisplay.elapsed
    var menuBarShowsClock = true
    var menuBarShowsSeconds = true
    var menuBarUsesProjectColor = false
    var workspace = WorkspacePreferences()
    var projectVisibility = ProjectVisibilityPreferences()
}
