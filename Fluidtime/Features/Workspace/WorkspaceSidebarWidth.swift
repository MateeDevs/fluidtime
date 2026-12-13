#if os(macOS)
    import AppKit
    import SwiftUI

    struct WorkspaceSidebarWidth: NSViewRepresentable {
        static let width: CGFloat = 210

        func makeNSView(context _: Context) -> SidebarLockView {
            SidebarLockView()
        }

        func updateNSView(_ view: SidebarLockView, context _: Context) {
            view.scheduleLock()
        }

        static func dismantleNSView(_ view: SidebarLockView, coordinator _: ()) {
            view.detach()
        }

        final class SidebarLockView: NSView {
            private var lockScheduled = false

            override func viewDidMoveToWindow() {
                super.viewDidMoveToWindow()
                if window == nil {
                    detach()
                } else {
                    scheduleLock()
                }
            }

            override func layout() {
                super.layout()
                scheduleLock()
            }

            func scheduleLock() {
                guard !lockScheduled, window != nil else { return }
                lockScheduled = true
                // SwiftUI updates its split items during layout. Apply the lock after that update.
                DispatchQueue.main.async { [weak self] in
                    guard let self, lockScheduled else { return }
                    lockScheduled = false
                    lockSidebar()
                }
            }

            func detach() {
                lockScheduled = false
            }

            private func lockSidebar() {
                guard let split = enclosingSplitView,
                      let controller = split.delegate as? NSSplitViewController,
                      let sidebar = controller.splitViewItems.first(where: { $0.behavior == .sidebar })
                else { return }
                if sidebar.canCollapse {
                    sidebar.canCollapse = false
                }
                if sidebar.canCollapseFromWindowResize {
                    sidebar.canCollapseFromWindowResize = false
                }
                if sidebar.isCollapsed {
                    sidebar.isCollapsed = false
                }
                let width = WorkspaceSidebarWidth.width
                if sidebar.minimumThickness != width {
                    sidebar.minimumThickness = width
                }
                if sidebar.maximumThickness != width {
                    sidebar.maximumThickness = width
                }
            }

            private var enclosingSplitView: NSSplitView? {
                var ancestor = superview
                while let view = ancestor {
                    if let split = view as? NSSplitView {
                        return split
                    }
                    ancestor = view.superview
                }
                return nil
            }
        }
    }
#endif
