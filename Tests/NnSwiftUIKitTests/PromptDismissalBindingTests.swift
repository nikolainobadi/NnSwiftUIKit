import Testing
import SwiftUI
@testable import NnSwiftUIKit

@MainActor
struct PromptDismissalBindingTests {
    @Test
    func `A presented prompt reads as presented`() {
        let sut = makeSUT(isPresented: true).sut

        #expect(sut.wrappedValue)
    }

    @Test
    func `A hidden prompt reads as not presented`() {
        let sut = makeSUT(isPresented: false).sut

        #expect(!sut.wrappedValue)
    }

    @Test
    func `Dismissing the prompt runs the dismiss action`() {
        let (sut, delegate) = makeSUT()

        sut.wrappedValue = false

        #expect(delegate.didDismiss)
    }

    @Test
    func `Presenting the prompt does not run the dismiss action`() {
        let (sut, delegate) = makeSUT()

        sut.wrappedValue = true

        #expect(!delegate.didDismiss)
    }
}


// MARK: - Mocks
private extension PromptDismissalBindingTests {
    final class MockDelegate {
        private(set) var didDismiss = false

        func dismiss() {
            didDismiss = true
        }
    }
}


// MARK: - SUT
private extension PromptDismissalBindingTests {
    func makeSUT(isPresented: Bool = true) -> (sut: Binding<Bool>, delegate: MockDelegate) {
        let delegate = MockDelegate()
        let sut = Binding.dismissal(isPresented: isPresented, onDismiss: delegate.dismiss)
        return (sut, delegate)
    }
}
