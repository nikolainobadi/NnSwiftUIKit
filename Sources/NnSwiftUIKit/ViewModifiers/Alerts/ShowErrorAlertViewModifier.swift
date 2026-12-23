import SwiftUI

struct ShowErrorAlertViewModifier: ViewModifier {
    @Binding var error: Error?

    func body(content: Content) -> some View {
        content
            .showingAlert(
                error?.title ?? "Error",
                message: error?.message ?? "An unknown error has occurred",
                isPresented: $error.isPresent()
            )
    }
}

public extension View {
    /// Displays an alert automatically when the bound `Error?` becomes non-nil.
    ///
    /// An `NnDisplayableError` supplies the alert's title and message. Any other error is titled "Error"
    /// and shows its localized description. After dismissal, the `error` binding is reset to `nil`.
    ///
    /// - Parameter error: A binding to an optional `Error`. When non-nil, an alert is presented.
    func showingError(error: Binding<Error?>) -> some View {
        modifier(ShowErrorAlertViewModifier(error: error))
    }
}


// MARK: - Extension Dependencies
extension Error {
    var title: String {
        return displayable?.title ?? "Error"
    }
    
    var message: String {
        return displayable?.message ?? localizedDescription
    }
    
    var displayable: NnDisplayableError? {
        return self as? NnDisplayableError
    }
}
