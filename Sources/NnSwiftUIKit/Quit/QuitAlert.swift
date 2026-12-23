#if os(macOS)
import AppKit

/// Shows a quit confirmation and waits for the user's answer.
@MainActor
struct QuitAlert {
    let confirmation: QuitConfirmation

    /// Whether the user chose to quit.
    func isConfirmed() -> Bool {
        let alert = NSAlert()
        alert.messageText = confirmation.title
        alert.informativeText = confirmation.message
        alert.addButton(withTitle: confirmation.confirmTitle)
        alert.addButton(withTitle: confirmation.cancelTitle)

        return alert.runModal() == .alertFirstButtonReturn
    }
}
#endif
