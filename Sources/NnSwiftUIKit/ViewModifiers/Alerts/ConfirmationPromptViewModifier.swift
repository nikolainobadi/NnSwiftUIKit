import SwiftUI

struct ConfirmationPromptViewModifier: ViewModifier {
    let isPresented: Bool
    let title: String
    let message: String
    let choices: [ConfirmationChoice]
    let cancel: ConfirmationCancel

    /// SwiftUI only ever writes `false` here — a dialog can't present itself —
    /// so every dismissal route funnels into the cancel action. That's why the
    /// modifier takes a plain `Bool` rather than a `Binding`: the caller has no
    /// setter left to write, since "what happens on dismiss" is already
    /// answered by `cancel`.
    private var presentation: Binding<Bool> {
        return .dismissal(isPresented: isPresented, onDismiss: cancel.action)
    }

    func body(content: Content) -> some View {
        content
            .confirmationDialog(title, isPresented: presentation, titleVisibility: .visible) {
                // Indexed rather than `Identifiable`: a synthesized id would be
                // reminted on every body evaluation, since callers build these
                // descriptors inline.
                ForEach(choices.indices, id: \.self) { index in
                    let choice = choices[index]
                    Button(choice.title, role: choice.role, action: choice.action)
                        #if !os(watchOS)
                        .keyboardShortcut(choice.isDefault ? .defaultAction : nil)
                        #endif
                }

                Button(cancel.title, role: .cancel, action: cancel.action)
                    #if !os(watchOS)
                    .keyboardShortcut(cancel.isDefault ? .defaultAction : nil)
                    #endif
            } message: {
                Text(message)
            }
    }
}

public extension View {
    /// A titled confirmation dialog with any number of action buttons plus a
    /// cancel button, each able to claim the Return key.
    ///
    /// SwiftUI's `.confirmationDialog` already does all of this, but only with
    /// buttons written inline — which is why the same title/message/buttons
    /// scaffolding gets repeated at every call site. Passing the buttons as
    /// values instead lets a caller build them conditionally (for example, a
    /// delete dialog that offers one or two destructive choices) without
    /// duplicating the surrounding dialog.
    ///
    /// `isPresented` is a plain `Bool`, not a `Binding`. A confirmation dialog
    /// is always presented *because* some state is set — a pending file, a
    /// non-empty drop — and dismissing it means clearing that state, which is
    /// exactly what `cancel` already does. Taking a `Binding` would force every
    /// caller to hand-write a setter that repeats its own cancel action, and
    /// leave room for the two to disagree. Here they cannot: Escape, clicking
    /// away, and the Cancel button all run `cancel.action`.
    /// - Parameters:
    ///   - title: The title of the dialog, always shown.
    ///   - message: The message shown below the title.
    ///   - isPresented: Whether the dialog is presented.
    ///   - choices: The action buttons, shown in order.
    ///   - cancel: The cancel button. Its action also runs on any other dismissal.
    /// - Returns: A modified view that presents the confirmation dialog.
    func confirmationPrompt(
        _ title: String,
        message: String,
        isPresented: Bool,
        choices: [ConfirmationChoice],
        cancel: ConfirmationCancel
    ) -> some View {
        modifier(
            ConfirmationPromptViewModifier(
                isPresented: isPresented,
                title: title,
                message: message,
                choices: choices,
                cancel: cancel
            )
        )
    }
}

/// One action button in a `confirmationPrompt` or `alertPrompt`. `isDefault`
/// binds Return to the button, which is how a dialog can preselect whichever
/// choice matches the user's saved preference.
public struct ConfirmationChoice {
    let title: String
    let role: ButtonRole?
    let isDefault: Bool
    let action: () -> Void

    public init(title: String, role: ButtonRole?, isDefault: Bool, action: @escaping () -> Void) {
        self.title = title
        self.role = role
        self.isDefault = isDefault
        self.action = action
    }
}

/// The dismissing button in a `confirmationPrompt` or `alertPrompt`.
/// Deliberately has no `role` — the modifier always applies `.cancel`, since
/// SwiftUI needs exactly one such button for Escape to dismiss the dialog. It
/// still carries a label and an action, so "Keep" or "Don't Delete" reads
/// naturally instead of a bare "Cancel", and it can take the Return key when the
/// preference points at it.
///
/// Its action is also what runs on any other dismissal — see the `presentation`
/// binding in either modifier.
public struct ConfirmationCancel {
    let title: String
    let isDefault: Bool
    let action: () -> Void

    public init(title: String, isDefault: Bool, action: @escaping () -> Void) {
        self.title = title
        self.isDefault = isDefault
        self.action = action
    }
}
