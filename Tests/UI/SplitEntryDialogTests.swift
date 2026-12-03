import AppKit
import ComposableArchitecture
@testable import FluidtimeCore
import SwiftUI
import Testing

@MainActor
struct SplitEntryDialogTests {
    @Test func `split dialog accepts a boundary inside the completed entry`() async throws {
        let calendar = try AnalyticsFixtures.calendar()
        let entry = try AnalyticsFixtures.entry("split", start: "2026-03-10T08:00:00Z", end: "2026-03-10T10:00:00Z")
        let initial = try #require(SplitEntryFeature.State(entry: entry))
        let store = Store(initialState: initial) { SplitEntryFeature() }
        let host = NSHostingView(rootView: SplitEntryView(store: store)
            .environment(\.calendar, calendar).environment(\.timeZone, calendar.timeZone))
        let window = ContainedPreviewWindow(contentRect: NSRect(x: 0, y: 0, width: 400, height: 300),
                                            styleMask: [.borderless], backing: .buffered, defer: false)
        let layoutStart = ContinuousClock.now
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        #expect(layoutStart.duration(to: .now) < .seconds(5))
        let field = try #require(findEditableField(host))
        #expect(field.stringValue == "09:00")
        #expect(window.makeFirstResponder(field))
        let editor = try #require(field.currentEditor() as? NSTextView)
        editor.selectAll(nil)
        editor.insertText("0937", replacementRange: editor.selectedRange())
        try await Task.sleep(for: .milliseconds(50))
        #expect(try store.point == (AnalyticsFixtures.date("2026-03-10T09:37:00Z")))
        #expect(!store.range.contains(entry.start))
        #expect(try !store.range.contains(#require(entry.end)))
        #expect(!window.isVisible)
    }

    private func findEditableField(_ view: NSView) -> NSTextField? {
        if let field = view as? NSTextField, field.isEditable {
            return field
        }
        return view.subviews.lazy.compactMap { findEditableField($0) }.first
    }
}
