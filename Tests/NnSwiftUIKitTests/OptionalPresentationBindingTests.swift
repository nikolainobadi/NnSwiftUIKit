import Testing
import SwiftUI
@testable import NnSwiftUIKit

@MainActor
struct OptionalPresentationBindingTests {
    @Test
    func `An existing value reads as presented`() {
        let sut = makeSUT(value: "item").sut

        #expect(sut.wrappedValue)
    }

    @Test
    func `A missing value reads as not presented`() {
        let sut = makeSUT(value: nil).sut

        #expect(!sut.wrappedValue)
    }

    @Test
    func `Dismissing clears the value`() {
        let (sut, store) = makeSUT(value: "item")

        sut.wrappedValue = false

        #expect(store.value == nil)
    }

    @Test
    func `Presenting leaves the existing value unchanged`() throws {
        let existingValue = "item"
        let (sut, store) = makeSUT(value: existingValue)

        sut.wrappedValue = true

        let value = try #require(store.value)
        #expect(value == existingValue)
    }
}


// MARK: - Mocks
private extension OptionalPresentationBindingTests {
    @MainActor
    final class MockStore {
        private(set) var value: String?

        init(value: String?) {
            self.value = value
        }

        func update(_ newValue: String?) {
            value = newValue
        }
    }
}


// MARK: - SUT
private extension OptionalPresentationBindingTests {
    func makeSUT(value: String?) -> (sut: Binding<Bool>, store: MockStore) {
        let store = MockStore(value: value)
        let binding = Binding<String?>(
            get: { store.value },
            set: { store.update($0) }
        )
        return (binding.isPresent(), store)
    }
}
