import SwiftUI

extension Binding where Value == Bool {
    /// A presentation binding for prompts that take a plain `Bool` instead of a `Binding`.
    ///
    /// SwiftUI only ever writes `false` to a presentation binding, since a dialog can't
    /// present itself. So every dismissal route (Escape, clicking away, or a button)
    /// funnels into `onDismiss`, and writing `true` does nothing.
    /// - Parameters:
    ///   - isPresented: The value the getter returns.
    ///   - onDismiss: The closure run whenever the binding is written `false`.
    @MainActor
    static func dismissal(isPresented: Bool, onDismiss: @escaping () -> Void) -> Binding<Bool> {
        return Binding(
            get: { isPresented },
            set: { if !$0 { onDismiss() } }
        )
    }
}
