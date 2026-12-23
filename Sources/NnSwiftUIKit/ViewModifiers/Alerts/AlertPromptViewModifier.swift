import SwiftUI

struct AlertPromptViewModifier: ViewModifier {
    let isPresented: Bool
    let title: String
    let message: String
    let field: AlertField
    let confirm: ConfirmationChoice
    let cancel: ConfirmationCancel

    /// Same contract as `confirmationPrompt`: an alert can't present itself, so
    /// SwiftUI only ever writes `false` here and every dismissal route runs the
    /// cancel action.
    private var presentation: Binding<Bool> {
        return .dismissal(isPresented: isPresented, onDismiss: cancel.action)
    }

    func body(content: Content) -> some View {
        content
            .alert(title, isPresented: presentation) {
                TextField(field.placeholder, text: field.text)

                Button(confirm.title, role: confirm.role, action: confirm.action)
                    #if !os(watchOS)
                    .keyboardShortcut(confirm.isDefault ? .defaultAction : nil)
                    #endif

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
    /// A titled alert with one text field, a confirm button, and a cancel button.
    ///
    /// The caller owns the field's text, which is the point: the binding can be
    /// seeded before the alert appears, so a rename opens with the current name
    /// already filled in. A modifier holding its own field state can't do that.
    ///
    /// `isPresented` is a plain `Bool` for the same reason as
    /// `confirmationPrompt` — dismissal means clearing whatever state raised the
    /// alert, and `cancel` already says how.
    /// - Parameters:
    ///   - title: The title of the alert.
    ///   - message: The message shown below the title.
    ///   - isPresented: Whether the alert is presented.
    ///   - field: The text field, bound to caller-owned text.
    ///   - confirm: The confirm button.
    ///   - cancel: The cancel button. Its action also runs on any other dismissal.
    /// - Returns: A modified view that presents the alert.
    func alertPrompt(
        _ title: String,
        message: String,
        isPresented: Bool,
        field: AlertField,
        confirm: ConfirmationChoice,
        cancel: ConfirmationCancel
    ) -> some View {
        modifier(
            AlertPromptViewModifier(
                isPresented: isPresented,
                title: title,
                message: message,
                field: field,
                confirm: confirm,
                cancel: cancel
            )
        )
    }
}

/// The text field in an `alertPrompt`. The binding stays with the caller so the
/// field can be seeded before presentation and read after confirmation.
public struct AlertField {
    let placeholder: String
    let text: Binding<String>

    public init(placeholder: String, text: Binding<String>) {
        self.placeholder = placeholder
        self.text = text
    }
}
