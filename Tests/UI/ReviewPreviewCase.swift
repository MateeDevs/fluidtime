import AppKit
import ComposableArchitecture
@testable import FluidtimeCore
import SwiftUI

struct ReviewPreviewCase {
    enum Screen { case menu, main, settings(AppFeature.SettingsTab), settingsContent(AppFeature.SettingsTab),
                       projectVisibility, editor, suggestions, label, projectBars, finishHover,
                       timeline(CGFloat),
                       feedback(TimerFeedback)

        var settingsSize: NSSize {
            if case .settings = self { return NSSize(width: 780, height: 580) }
            return NSSize(width: 600, height: 460)
        }
    }

    let name: String
    let screen: Screen
    var state: AppFeature.State
    var size: NSSize
    var settingsSearch = ""
    var dark = false
    var scroll: CGFloat = 0
    var increasedContrast = false
    var rightToLeft = false
    var editor: EntryEditorFeature.State?

    init(_ name: String, _ screen: Screen, state: AppFeature.State) {
        self.name = name
        self.screen = screen
        self.state = state
        switch screen {
        case .menu: size = NSSize(width: 420, height: state.isConnected ? 620 : (state.error == nil ? 290 : 420))
        case .main: size = NSSize(width: 1160, height: 760)
        case .settings, .settingsContent, .projectVisibility:
            size = screen.settingsSize
        case .projectBars, .finishHover: size = NSSize(width: 580, height: 210)
        case .timeline: size = NSSize(width: 520, height: 110)
        case .suggestions: size = NSSize(width: 440, height: 290)
        case .editor: size = NSSize(width: 460, height: 440)
        case .label: size = NSSize(width: 200, height: 32)
        case .feedback: size = NSSize(width: 240, height: 56)
        }
    }

    @MainActor
    private var suggestionPreview: AnyView {
        AnyView(TimerDescriptionField(text: .constant("a"), projectID: "", history: state.data.entries,
                                      projects: state.data.projects, selectProject: { _ in }, searching: true)
                .padding(16))
    }

    @MainActor
    var view: AnyView {
        var seed = state
        switch screen {
        case let .settings(page), let .settingsContent(page): seed.settingsTab = page
        default: break
        }
        let store = Store(initialState: seed) { ReviewPreviewReducer() }
        let content = switch screen {
        case .menu: AnyView(MenuBarView(store: store))
        case .main: AnyView(MainWindowView(store: store))
        case .settings: AnyView(SettingsView(store: store, search: settingsSearch))
        case .settingsContent: AnyView(SettingsPage(store: store))
        case .projectVisibility: AnyView(ProjectVisibilityList(store: store))
        case .projectBars: projectBarsPreview
        case .finishHover: finishHoverPreview
        case let .timeline(fraction): timelinePreview(fraction)
        case .suggestions:
            suggestionPreview
        case .label: AnyView(MenuBarLabelView(store: store))
        case .editor:
            AnyView(EntryEditorView(store: Store(initialState: editor!) {
                BindingReducer<EntryEditorFeature.State, EntryEditorFeature.Action,
                    EntryEditorFeature.Action.View>(action: \.view)
            }))
        case let .feedback(feedback): AnyView(TimerFeedbackView(feedback: feedback))
        }
        return AnyView(content
            .background(Color(nsColor: .windowBackgroundColor))
            .environment(\.calendar, state.user?.calendar ?? .current)
            .environment(\.timeZone, state.user?.calendar.timeZone ?? .current)
            .environment(\.locale, Locale(identifier:
                ProcessInfo.processInfo.environment["FLUIDTIME_PREVIEW_LANGUAGE"] ?? Locale.current.identifier))
            .environment(\.colorScheme, dark ? .dark : .light)
            .environment(\.layoutDirection, rightToLeft ? .rightToLeft : .leftToRight))
    }
}
