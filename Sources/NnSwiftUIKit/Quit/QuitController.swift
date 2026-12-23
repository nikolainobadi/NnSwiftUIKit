#if os(macOS)
import AppKit

/// Decides whether the app can quit, asking the user first when the app has something to confirm.
///
/// Return ``terminateReply()`` from `applicationShouldTerminate(_:)`. To quit when a window is closed,
/// pass ``quitFromCloseButton()`` to `onCloseButton(perform:)`.
///
/// **macOS only.**
@MainActor
public final class QuitController {
    private let confirmation: @MainActor (QuitTrigger) -> QuitConfirmation?
    private let isConfirmed: @MainActor (QuitConfirmation) -> Bool
    private let terminate: @MainActor () -> Void
    private var trigger: QuitTrigger = .quitCommand

    init(
        confirmation: @escaping @MainActor (QuitTrigger) -> QuitConfirmation?,
        isConfirmed: @escaping @MainActor (QuitConfirmation) -> Bool,
        terminate: @escaping @MainActor () -> Void
    ) {
        self.confirmation = confirmation
        self.isConfirmed = isConfirmed
        self.terminate = terminate
    }

    /// - Parameter confirmation: What to ask before quitting, or nil to quit without asking. Runs on every
    ///   quit attempt, so it can depend on what the app is doing at that moment.
    public convenience init(confirmation: @escaping @MainActor (QuitTrigger) -> QuitConfirmation?) {
        self.init(
            confirmation: confirmation,
            isConfirmed: { QuitAlert(confirmation: $0).isConfirmed() },
            terminate: { NSApplication.shared.terminate(nil) }
        )
    }
}

// MARK: - Quitting
public extension QuitController {
    /// The answer for `applicationShouldTerminate(_:)`. Waits for the user when it has to ask.
    func terminateReply() -> NSApplication.TerminateReply {
        guard let confirmation = confirmation(trigger) else { return .terminateNow }

        return isConfirmed(confirmation) ? .terminateNow : .terminateCancel
    }

    /// Quits the app, reporting ``QuitTrigger/closeButton`` as the trigger.
    func quitFromCloseButton() {
        trigger = .closeButton
        // `terminate(_:)` returns only when the quit is cancelled, and a later ⌘Q must not count as a window close.
        defer { trigger = .quitCommand }

        terminate()
    }
}
#endif
