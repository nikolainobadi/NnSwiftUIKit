import SwiftUI

struct TextFieldAlertViewModifier<Item>: ViewModifier {
    @Binding var item: Item?
    @Binding var text: String

    let title: String
    let message: String?
    let placeholder: (Item) -> String
    let disableAutocorrection: Bool
    let isValid: (String) -> Bool
    let saveInfo: AccessibleItemInfo
    let cancelInfo: AccessibleItemInfo
    let onSave: (Item, String) -> Void
    let secondaryInfo: AccessibleItemInfo?
    let onSecondary: ((Item) -> Void)?

    func body(content: Content) -> some View {
        content
            .alert(title, isPresented: $item.isPresent(), presenting: item) { item in
                TextField(placeholder(item), text: $text)
                    .autocorrectionDisabled(disableAutocorrection)

                Button(saveInfo.prompt) {
                    onSave(item, text)
                }
                .disabled(!isValid(text))
                .setOptionalAccessibiltyId(saveInfo.accessibilityId)

                if let secondaryInfo, let onSecondary {
                    Button(secondaryInfo.prompt, role: .destructive) {
                        onSecondary(item)
                    }
                    .setOptionalAccessibiltyId(secondaryInfo.accessibilityId)
                }

                Button(cancelInfo.prompt, role: .cancel) { }
                    .setOptionalAccessibiltyId(cancelInfo.accessibilityId)
            } message: { _ in
                if let message {
                    Text(message)
                }
            }
    }
}

public extension View {
    /// Presents an alert with a text field while `item` is non-nil. `item` is reset to `nil` when the alert dismisses.
    ///
    /// - Parameters:
    ///   - title: The alert title.
    ///   - message: Optional text shown under the title (e.g. validation rules). Default is `nil`.
    ///   - item: The item being edited; the alert is shown while this is non-nil.
    ///   - text: The field's text. Set it before presenting to pre-fill the field.
    ///   - placeholder: The field placeholder for the presented item.
    ///   - disableAutocorrection: Turns off autocorrection for the field. Default is `false`.
    ///   - isValid: The save button is disabled while this returns `false`. By default, any text is valid.
    ///   - saveInfo: Label and accessibility ID for the save button. Default label is "Save".
    ///   - cancelInfo: Label and accessibility ID for the cancel button. Default label is "Cancel".
    ///   - onSave: Called with the presented item and the current text.
    ///   - secondaryInfo: Label and accessibility ID for an optional destructive button. The button is hidden when this is `nil`, which is the default.
    ///   - onSecondary: Called with the presented item when the secondary button is tapped. The button is hidden when this is `nil`, which is the default.
    /// - Returns: A modified view that shows a text field alert while `item` has a value.
    func textFieldAlert<Item>(
        _ title: String,
        message: String? = nil,
        item: Binding<Item?>,
        text: Binding<String>,
        placeholder: @escaping (Item) -> String,
        disableAutocorrection: Bool = false,
        isValid: @escaping (String) -> Bool = { _ in true },
        saveInfo: AccessibleItemInfo = .init(prompt: "Save"),
        cancelInfo: AccessibleItemInfo = .init(prompt: "Cancel"),
        onSave: @escaping (Item, String) -> Void,
        secondaryInfo: AccessibleItemInfo? = nil,
        onSecondary: ((Item) -> Void)? = nil
    ) -> some View {
        modifier(
            TextFieldAlertViewModifier(
                item: item,
                text: text,
                title: title,
                message: message,
                placeholder: placeholder,
                disableAutocorrection: disableAutocorrection,
                isValid: isValid,
                saveInfo: saveInfo,
                cancelInfo: cancelInfo,
                onSave: onSave,
                secondaryInfo: secondaryInfo,
                onSecondary: onSecondary
            )
        )
    }
}
