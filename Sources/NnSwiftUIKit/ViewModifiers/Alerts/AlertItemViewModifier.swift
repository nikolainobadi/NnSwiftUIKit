import SwiftUI

/// A value that supplies the title and message of a dismiss-only alert.
public protocol AlertItem: Identifiable, Sendable {
    /// The title of the alert.
    var title: String { get }

    /// The message to display in the alert.
    var message: String { get }
}

public extension View {
    /// Displays a dismiss-only alert whenever `item` is non-nil.
    ///
    /// Dismissing the alert resets the `item` binding to `nil`.
    /// - Parameters:
    ///   - item: A binding to the optional item that supplies the alert's title and message.
    ///   - cancelInfo: Information about the alert's button. If `nil`, uses the environment value set via `.showingAlertButtonInfo(_:)` or `.showingAlertButtonPrompt(_:)`.
    /// - Returns: A modified view that shows an alert while `item` has a value.
    func showingAlert<Item: AlertItem>(
        item: Binding<Item?>,
        cancelInfo: AccessibleItemInfo? = nil
    ) -> some View {
        showingAlert(
            item.wrappedValue?.title ?? "",
            message: item.wrappedValue?.message ?? "",
            cancelInfo: cancelInfo,
            isPresented: item.isPresent()
        )
    }
}
