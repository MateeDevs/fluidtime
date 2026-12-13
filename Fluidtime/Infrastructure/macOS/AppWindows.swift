#if os(macOS)
    import AppKit
    import ComposableArchitecture
    import SwiftUI

    @MainActor
    final class AppWindows: NSObject, NSWindowDelegate {
        static let shared = AppWindows()
        static let minimumMainContentSize = NSSize(width: 860, height: 560)

        private var store: StoreOf<AppFeature>?
        private var mainWindow: NSWindow?
        private var loadingPanel: NSPanel?

        func configure(store: StoreOf<AppFeature>) {
            self.store = store
        }

        func showMain() {
            guard let store else { return }
            if store.isLoadingAccount, mainWindow?.isVisible != true {
                showLoadingPanel(store)
                return
            }
            showWorkspace(store, activate: true)
        }

        private func showWorkspace(_ store: StoreOf<AppFeature>, activate: Bool) {
            if mainWindow == nil {
                #if FLUIDTIME_ALPHA
                    let title = String(localized: .alphaTitle)
                #else
                    let title = String(localized: .fluidtime)
                #endif
                let window = makeWindow(title: title, size: NSSize(width: 1160, height: 760))
                // Keep native toolbar backgrounds and content in the same window coordinate space.
                window.styleMask.formUnion([.resizable, .fullSizeContentView])
                window.toolbarStyle = .unified
                let hosting = NSHostingController(rootView: MainWindowView(store: store))
                // Let the explicit window limit govern resizing rather than a toolbar control's ideal width.
                hosting.sizingOptions = []
                window.contentViewController = hosting
                let minimum = Self.minimumMainContentSize
                window.contentMinSize = minimum
                window.setFrameAutosaveName("Fluidtime.MainWindow")
                let restoredSize = window.contentRect(forFrameRect: window.frame).size
                window.setContentSize(NSSize(width: max(minimum.width, restoredSize.width),
                                             height: max(minimum.height, restoredSize.height)))
                mainWindow = window
            }
            if activate {
                show(mainWindow)
            } else {
                mainWindow?.orderFront(nil)
            }
            store.send(.interface(.mainWindowOpenChanged(true)))
        }

        private func showLoadingPanel(_ store: StoreOf<AppFeature>) {
            if let loadingPanel {
                show(loadingPanel)
                return
            }
            let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 300, height: 140),
                                styleMask: [.titled, .fullSizeContentView], backing: .buffered, defer: false)
            panel.title = String(localized: .fluidtime)
            panel.titleVisibility = .hidden
            panel.titlebarAppearsTransparent = true
            for button in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton] {
                panel.standardWindowButton(button)?.isHidden = true
            }
            panel.hidesOnDeactivate = false
            panel.isReleasedWhenClosed = false
            panel.isMovableByWindowBackground = true
            panel.delegate = self
            loadingPanel = panel
            panel.contentView = NSHostingView(rootView: AccountLoadingPanel(store: store) { [weak self, weak panel] in
                guard let self, let panel, loadingPanel === panel else { return }
                loadingPanel = nil
                panel.close()
                showWorkspace(store, activate: NSApp.isActive)
            })
            panel.center()
            show(panel)
            store.send(.interface(.mainWindowOpenChanged(true)))
        }

        func windowWillClose(_ notification: Notification) {
            guard let window = notification.object as? NSWindow else { return }
            if window === loadingPanel {
                loadingPanel = nil
                store?.send(.interface(.mainWindowOpenChanged(false)))
            } else if window === mainWindow {
                store?.send(.interface(.mainWindowOpenChanged(false)))
            }
        }

        func windowWillResize(_ sender: NSWindow, to frameSize: NSSize) -> NSSize {
            guard sender === mainWindow else { return frameSize }
            let content = NSRect(origin: .zero, size: Self.minimumMainContentSize)
            let minimum = sender.frameRect(forContentRect: content).size
            return NSSize(width: max(minimum.width, frameSize.width), height: max(minimum.height, frameSize.height))
        }

        private func makeWindow(title: String, size: NSSize) -> NSWindow {
            let window = NSWindow(
                contentRect: NSRect(origin: .zero, size: size),
                styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false
            )
            window.title = title
            window.isReleasedWhenClosed = false
            window.tabbingMode = .disallowed
            window.delegate = self
            window.center()
            return window
        }

        private func show(_ window: NSWindow?) {
            NSApplication.shared.setActivationPolicy(.regular)
            if window?.isMiniaturized == true {
                window?.deminiaturize(nil)
            }
            window?.makeKeyAndOrderFront(nil)
            NSApplication.shared.activate(ignoringOtherApps: true)
        }
    }
#endif
