#if os(macOS)
import SwiftUI

struct CloseButtonViewModifier: ViewModifier {
    let action: () -> Void

    func body(content: Content) -> some View {
        content
            .background(CloseButtonOverride(action: action))
    }
}

// MARK: - Close Button Override
struct CloseButtonOverride: NSViewRepresentable {
    let action: () -> Void

    func makeNSView(context: Context) -> WindowView {
        return .init(closeAction: action)
    }

    func updateNSView(_ view: WindowView, context: Context) {
        view.closeAction = action
    }
}

// MARK: - Window View
extension CloseButtonOverride {
    final class WindowView: NSView {
        private weak var originalTarget: AnyObject?
        private var originalAction: Selector?

        var closeAction: () -> Void

        init(closeAction: @escaping () -> Void) {
            self.closeAction = closeAction
            super.init(frame: .zero)
        }

        required init?(coder: NSCoder) {
            return nil
        }

        override func viewWillMove(toWindow newWindow: NSWindow?) {
            super.viewWillMove(toWindow: newWindow)
            restoreCloseButton()
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            overrideCloseButton()
        }
    }
}

// MARK: - Private Methods
private extension CloseButtonOverride.WindowView {
    var closeButton: NSButton? {
        return window?.standardWindowButton(.closeButton)
    }

    // When SwiftUI swaps one screen for another, the new view can arrive before the old one leaves.
    // Saving the old view as the original target would leave the button stuck once both are gone.
    func overrideCloseButton() {
        guard let closeButton else { return }

        if let current = closeButton.target as? CloseButtonOverride.WindowView {
            originalTarget = current.originalTarget
            originalAction = current.originalAction
        } else {
            originalTarget = closeButton.target
            originalAction = closeButton.action
        }

        closeButton.target = self
        closeButton.action = #selector(closeButtonClicked)
    }

    func restoreCloseButton() {
        guard let closeButton, closeButton.target === self else { return }

        closeButton.target = originalTarget
        closeButton.action = originalAction
    }

    @objc func closeButtonClicked() {
        closeAction()
    }
}

public extension View {
    /// Runs an action when this view's window is asked to close by its close button or ⌘W,
    /// instead of closing the window.
    ///
    /// Use it once per window. To close the window from the action, call `NSWindow.close()`.
    /// `performClose(_:)` runs the action again.
    ///
    /// The window's delegate isn't asked `windowShouldClose(_:)`, so a "save changes?" prompt that
    /// relies on it won't appear. The window needs an enabled close button. Quitting with ⌘Q doesn't
    /// run the action.
    ///
    /// **macOS only.**
    ///
    /// - Parameter action: Runs in place of closing the window.
    /// - Returns: A view that replaces its window's close behavior while it is in the window.
    func onCloseButton(perform action: @escaping () -> Void) -> some View {
        modifier(CloseButtonViewModifier(action: action))
    }
}
#endif
