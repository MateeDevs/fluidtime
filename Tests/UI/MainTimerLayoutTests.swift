import AppKit
import ComposableArchitecture
@testable import FluidtimeCore
import SwiftUI
import Testing

@MainActor
struct MainTimerLayoutTests {
    @Test(.enabled(if: ProcessInfo.processInfo.environment["FLUIDTIME_VIEWPORT_CHECK"] == "1"))
    func `timer totals reflow vertically when the detail pane narrows`() throws {
        let fixtures = try ReviewPreviewFixtures()
        for running in [true, false] {
            var state = fixtures.state
            if !running {
                state.data.active = nil
            }
            let store = Store(initialState: state) { ReviewPreviewReducer() }
            func size(at width: CGFloat) -> CGSize {
                NSHostingView(rootView: WorkspaceTimerTotals(store: store)
                    .frame(width: width, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)).fittingSize
            }
            let narrow = size(at: 160)
            let wide = size(at: 800)
            #expect(wide.height > 0)
            #expect(narrow.height > wide.height)
        }
    }
}
