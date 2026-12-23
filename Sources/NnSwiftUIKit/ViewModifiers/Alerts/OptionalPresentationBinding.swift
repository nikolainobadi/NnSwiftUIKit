import SwiftUI

extension Binding {
    /// Bridges an optional binding to the `Binding<Bool>` that presentation modifiers expect.
    ///
    /// Reads `true` while the value is non-nil. Writing `false`, as SwiftUI does on dismissal,
    /// clears the value to `nil`. Writing `true` does nothing, since there is no value to present.
    @MainActor
    func isPresent<Wrapped>() -> Binding<Bool> where Value == Wrapped? {
        return Binding<Bool>(
            get: { wrappedValue != nil },
            set: { if !$0 { wrappedValue = nil } }
        )
    }
}
