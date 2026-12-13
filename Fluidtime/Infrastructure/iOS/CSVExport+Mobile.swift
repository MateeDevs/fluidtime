#if os(iOS)
    import UIKit
    import UniformTypeIdentifiers

    /// Saves a CSV document with the system document picker, matching the save panel used on macOS.
    @MainActor
    enum CSVExport {
        static func save(_ document: CSVDocument) async throws -> Bool {
            let folder = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString, isDirectory: true)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            defer { try? FileManager.default.removeItem(at: folder) }
            let url = folder.appendingPathComponent(document.filename)
            try document.contents.write(to: url, atomically: true, encoding: .utf8)
            guard let presenter = UIApplication.shared.topViewController else { return false }
            let delegate = DocumentExportDelegate()
            let picker = UIDocumentPickerViewController(forExporting: [url], asCopy: true)
            picker.delegate = delegate
            return await withCheckedContinuation { continuation in
                delegate.finish = { continuation.resume(returning: $0) }
                presenter.present(picker, animated: true)
            }
        }
    }

    @MainActor
    private final class DocumentExportDelegate: NSObject, UIDocumentPickerDelegate {
        var finish: ((Bool) -> Void)?

        func documentPicker(_: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            complete(!urls.isEmpty)
        }

        func documentPickerWasCancelled(_: UIDocumentPickerViewController) {
            complete(false)
        }

        private func complete(_ saved: Bool) {
            let finish = finish
            self.finish = nil
            finish?(saved)
        }
    }

    extension UIApplication {
        /// The frontmost view controller of the active scene, used to present system pickers.
        var topViewController: UIViewController? {
            let scenes = connectedScenes.compactMap { $0 as? UIWindowScene }
            let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
            var controller = scene?.keyWindow?.rootViewController
            while let presented = controller?.presentedViewController {
                controller = presented
            }
            return controller
        }
    }
#endif
