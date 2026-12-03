import AppKit
@testable import FluidtimeCore
import SwiftUI
import Testing

@MainActor
struct TimeEntryFieldTests {
    @Test func `type an exact time directly into the inline field`() async throws {
        let calendar = try AnalyticsFixtures.calendar()
        let original = try AnalyticsFixtures.date("2026-12-03T08:30:00Z")
        var value = original
        let host = NSHostingView(rootView: TimeEntryField(title: .editorStart, selection: Binding(
            get: { value }, set: { value = $0 }
        )).environment(\.calendar, calendar))
        let window = ContainedPreviewWindow(contentRect: NSRect(x: 0, y: 0, width: 150, height: 50),
                                            styleMask: [.borderless], backing: .buffered, defer: false)
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        let field = try #require(textField(in: host))
        #expect(field.stringValue == "08:30")
        #expect(window.makeFirstResponder(field))
        let editor = try #require(field.currentEditor() as? NSTextView)
        editor.selectAll(nil)
        editor.insertText("1243", replacementRange: editor.selectedRange())
        try await Task.sleep(for: .milliseconds(50))
        #expect(try value == (AnalyticsFixtures.date("2026-12-03T12:43:00Z")))
        #expect(!window.isVisible)
    }

    private func textField(in view: NSView) -> NSTextField? {
        if let field = view as? NSTextField {
            return field
        }
        return view.subviews.lazy.compactMap { textField(in: $0) }.first
    }
}
