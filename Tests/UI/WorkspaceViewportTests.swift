import AppKit
import ComposableArchitecture
@testable import FluidtimeCore
import SwiftUI
import Testing

/// Opt-in offscreen checks use fictional state and never execute service effects.
@MainActor
struct WorkspaceViewportTests {
    @Test(.enabled(if: ProcessInfo.processInfo.environment["FLUIDTIME_VIEWPORT_CHECK"] == "1"))
    func `daily list stays inside the window and reaches both ends`() async throws {
        NSApplication.shared.appearance = NSAppearance(named: .aqua)
        let fixtures = try ReviewPreviewFixtures()
        var state = fixtures.preview("viewport", .main).state
        state.workspace.tab = .daily
        state.workspace.analysisPeriod = .last30Days
        let store = Store(initialState: state) { ReviewPreviewReducer() }
        let minimumSize = AppWindows.minimumMainContentSize
        let window = ContainedPreviewWindow(contentRect: NSRect(origin: .zero, size: minimumSize),
                                            styleMask: [.titled, .closable, .resizable, .fullSizeContentView],
                                            backing: .buffered, defer: false)
        window.toolbarStyle = .unified
        window.isReleasedWhenClosed = false
        let hosting = NSHostingController(rootView: MainWindowView(store: store))
        hosting.sizingOptions = []
        window.contentViewController = hosting
        defer { window.close() }
        let capture = try ReviewPreviewCapture()
        let sizes = [minimumSize, NSSize(width: 940, height: 620), NSSize(width: 1040, height: 760)]
        for size in sizes {
            window.setContentSize(size)
            try await Task.sleep(for: .milliseconds(500))
            capture.settle()
            try checkViewport(hosting.view, window: window, capture: capture,
                              state: state, name: "daily-\(Int(size.width))")
        }
        try await checkTabTransitions(store, hosting: hosting, window: window)
        try capture.finish()
    }

    private func checkTabTransitions(
        _ store: StoreOf<AppFeature>, hosting: NSHostingController<MainWindowView>, window: NSWindow
    ) async throws {
        let buttons = try [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton].map {
            try #require(window.standardWindowButton($0))
        }
        let frames = buttons.map { $0.convert($0.bounds, to: nil) }
        let split = try #require(descendants(hosting.view).compactMap { $0 as? NSSplitView }.first)
        let sidebar = try #require(split.arrangedSubviews.first)
        let width = sidebar.bounds.width
        for tab in WorkspaceFeature.Tab.allCases {
            store.send(.workspace(.view(.binding(.set(\.tab, tab)))))
            for frame in 0 ..< 20 {
                try await Task.sleep(for: .milliseconds(16))
                hosting.view.layoutSubtreeIfNeeded()
                #expect(
                    abs(sidebar.bounds.width - width) <= 1,
                    "tab \(tab), frame \(frame), width \(sidebar.bounds.width), expected \(width)"
                )
                #expect(buttons.map { $0.convert($0.bounds, to: nil) } == frames)
            }
        }
        #expect(!window.isVisible && !window.isKeyWindow && !window.isMainWindow)
    }

    private func checkViewport(
        _ root: NSView, window: NSWindow, capture: ReviewPreviewCapture,
        state: AppFeature.State, name: String
    ) throws {
        let views = descendants(root)
        let split = try #require(views.compactMap { $0 as? NSSplitView }.first)
        #expect(root.bounds.insetBy(dx: -1, dy: -1).contains(split.convert(split.bounds, to: root)))
        let detail = try #require(split.arrangedSubviews.last)
        let tables = descendants(detail).compactMap { $0 as? NSTableView }
        let daily = try #require(tables.max { $0.numberOfRows < $1.numberOfRows })
        #expect(daily.numberOfRows > 4)
        #expect(daily.bounds.width >= 430)
        #expect(split.arrangedSubviews.count == 2)
        let sidebar = try #require(split.arrangedSubviews.first)
        #expect(!sidebar.isHidden)
        #expect((179 ... 321).contains(sidebar.bounds.width))
        for position: CGFloat in [190, 300, 240] {
            split.setPosition(position, ofDividerAt: 0)
            capture.settle()
            root.layoutSubtreeIfNeeded()
            #expect(abs(sidebar.bounds.width - position) <= 1)
            #expect(!split.isSubviewCollapsed(sidebar))
        }
        let scroll = try #require(daily.enclosingScrollView)
        let viewport = scroll.convert(scroll.bounds, to: root)
        #expect(root.bounds.insetBy(dx: -1, dy: -1).contains(viewport))
        for bottom in [false, true] {
            let row = bottom ? daily.numberOfRows - 1 : 0
            daily.scrollRowToVisible(row)
            capture.settle()
            let rect = daily.rect(ofRow: row)
            let edge = bottom ? rect.maxY - 1 : rect.minY
            daily.scrollToVisible(NSRect(x: 0, y: edge, width: 1, height: 1))
            capture.settle()
            let visible = daily.visibleRect
            let finalRect = daily.rect(ofRow: row)
            #expect(bottom ? finalRect.maxY <= visible.maxY + 1 : finalRect.minY >= visible.minY - 1)
            let preview = ReviewPreviewCase("\(name)-\(bottom ? "bottom" : "top")", .main, state: state)
            try capture.save(window, preview: preview)
        }
        #expect(!window.isVisible && !window.isKeyWindow && !window.isMainWindow)
    }

    private func descendants(_ view: NSView) -> [NSView] {
        [view] + view.subviews.flatMap { descendants($0) }
    }
}
