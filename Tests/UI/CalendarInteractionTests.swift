import AppKit
import ComposableArchitecture
@testable import FluidtimeCore
import SwiftUI
import Testing

@MainActor
struct CalendarInteractionTests {
    @Test func `week header leaves room for entries and pointer clicks reach the entry`() async throws {
        let calendar = try AnalyticsFixtures.calendar()
        let week = try #require(calendar.dateInterval(of: .weekOfYear, for: .now))
        let start = week.start.addingTimeInterval(8 * 3600)
        let entry = ReviewPreviewFixtures.entry("click", start: start, end: start.addingTimeInterval(3600))
        var state = try ReviewPreviewFixtures().state
        state.data.entries = [entry]
        let store = Store(initialState: state) { AppFeature() } withDependencies: {
            $0.system.setDockIconVisible = { _ in }
        }
        let view = EntryCalendarView(app: store, lunchWindow: LunchWindow(), canEdit: true) {
            store.send(.view(.editTapped($0, surface: .calendar)))
        }
        .overlayPreferenceValue(CalendarEditorAnchor.self) { anchor in
            GeometryReader { geometry in
                if let anchor {
                    let rect = geometry[anchor]
                    AnchorProbe()
                        .frame(width: rect.width, height: rect.height)
                        .position(x: rect.midX, y: rect.midY)
                }
            }.allowsHitTesting(false)
        }
        .environment(\.calendar, calendar).environment(\.timeZone, calendar.timeZone)
        let size = NSSize(width: 650, height: 700)
        let window = ContainedPreviewWindow(contentRect: NSRect(origin: .zero, size: size), styleMask: [.borderless],
                                            backing: .buffered, defer: false)
        let host = NSHostingView(rootView: view)
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        try await Task.sleep(for: .milliseconds(200))
        host.displayIfNeeded()
        let scroll = try #require(descendants(host).compactMap { $0 as? NSScrollView }.first)
        #expect(scroll.bounds.height > size.height - 125)
        let target = try #require(descendants(host).first { $0.toolTip?.contains(entry.title) == true })
        let point = target.convert(NSPoint(x: target.bounds.midX, y: target.bounds.midY), to: host)
        let viewport = host.convert(scroll.contentView.bounds, from: scroll.contentView)
        #expect(viewport.contains(point))
        let frameView = try #require(host.superview)
        let location = host.convert(point, to: nil)
        try click(1, frameView: frameView, target: target, at: location, in: window)
        #expect(store.destination == nil)
        try click(2, frameView: frameView, target: target, at: location, in: window)
        try await Task.sleep(for: .milliseconds(150))
        #expect(store.destination?.editor?.id == entry.id)
        #expect(store.destination?.editor?.surface == .calendar)
        try checkAnchor(in: host, for: target, at: point)
        #expect(!window.isVisible)
    }

    private func checkAnchor(in host: NSView, for target: NSView, at point: NSPoint) throws {
        let probe = try #require(descendants(host).first { $0.identifier?.rawValue == "editor-anchor" })
        let actual = probe.convert(probe.bounds, to: host)
        #expect(actual.insetBy(dx: -1, dy: -1).contains(point))
        #expect(abs(actual.width - target.bounds.width) <= 1)
        #expect(abs(actual.height - target.bounds.height) <= 1)
    }

    private func click(
        _ count: Int,
        frameView: NSView,
        target: NSView,
        at location: NSPoint,
        in window: NSWindow
    ) throws {
        let hit = try #require(frameView.hitTest(location))
        #expect(hit === target)
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            let event = try #require(NSEvent.mouseEvent(with: type, location: location, modifierFlags: [],
                                                        timestamp: ProcessInfo.processInfo.systemUptime,
                                                        windowNumber: window.windowNumber, context: nil,
                                                        eventNumber: count, clickCount: count, pressure: 1))
            if type == .leftMouseDown {
                hit.mouseDown(with: event)
            } else {
                hit.mouseUp(with: event)
            }
        }
    }

    private func descendants(_ view: NSView) -> [NSView] {
        [view] + view.subviews.flatMap(descendants)
    }
}

private struct AnchorProbe: NSViewRepresentable {
    func makeNSView(context _: Context) -> NSView {
        let view = NSView()
        view.identifier = .init("editor-anchor")
        return view
    }

    func updateNSView(_: NSView, context _: Context) {}
}
