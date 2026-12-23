#if os(macOS)
/// What started a quit.
public enum QuitTrigger: Sendable {
    /// ⌘Q, the app menu, the Dock, logging out, or anything else that asks the app to quit.
    case quitCommand
    /// ``QuitController/quitFromCloseButton()``.
    case closeButton
}

/// The text of the alert that asks the user before the app quits.
public struct QuitConfirmation: Equatable, Sendable {
    public let title: String
    public let message: String
    public let confirmTitle: String
    public let cancelTitle: String

    public init(title: String, message: String, confirmTitle: String = "Quit", cancelTitle: String = "Cancel") {
        self.title = title
        self.message = message
        self.confirmTitle = confirmTitle
        self.cancelTitle = cancelTitle
    }
}
#endif
