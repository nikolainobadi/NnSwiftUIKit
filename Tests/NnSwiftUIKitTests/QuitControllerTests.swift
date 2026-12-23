#if os(macOS)
import AppKit
import Testing
@testable import NnSwiftUIKit

@MainActor
struct QuitControllerTests {
    @Test
    func `Quitting with nothing to confirm goes ahead without asking`() {
        let (sut, delegate) = makeSUT(confirmation: nil)

        #expect(sut.terminateReply() == .terminateNow)
        #expect(delegate.askedConfirmations.isEmpty)
    }

    @Test(arguments: [(true, NSApplication.TerminateReply.terminateNow), (false, .terminateCancel)])
    func `The user's answer decides whether the app quits`(isConfirmed: Bool, reply: NSApplication.TerminateReply) {
        let confirmation = QuitConfirmation(title: "Quit?", message: "Work is running.")
        let (sut, delegate) = makeSUT(confirmation: confirmation, isConfirmed: isConfirmed)

        #expect(sut.terminateReply() == reply)
        #expect(delegate.askedConfirmations == [confirmation])
    }
}


// MARK: - Quit Trigger
extension QuitControllerTests {
    @Test
    func `Quitting from the close button reports the close button as the trigger`() {
        let (sut, delegate) = makeSUT()

        sut.quitFromCloseButton()

        #expect(delegate.triggers == [.closeButton])
    }

    @Test
    func `A quit after a cancelled window close is not treated as a window close`() {
        let (sut, delegate) = makeSUT()

        sut.quitFromCloseButton()
        _ = sut.terminateReply()

        #expect(delegate.triggers == [.closeButton, .quitCommand])
    }
}


// MARK: - Mocks
private extension QuitControllerTests {
    @MainActor
    final class MockDelegate {
        private let confirmation: QuitConfirmation?
        private let isConfirmed: Bool

        private(set) var triggers: [QuitTrigger] = []
        private(set) var askedConfirmations: [QuitConfirmation] = []

        /// Stands in for AppKit, which asks the app delegate for a reply while it terminates.
        var onTerminate: () -> Void = {}

        init(confirmation: QuitConfirmation?, isConfirmed: Bool) {
            self.confirmation = confirmation
            self.isConfirmed = isConfirmed
        }

        func makeConfirmation(for trigger: QuitTrigger) -> QuitConfirmation? {
            triggers.append(trigger)
            return confirmation
        }

        func ask(_ confirmation: QuitConfirmation) -> Bool {
            askedConfirmations.append(confirmation)
            return isConfirmed
        }
    }
}


// MARK: - SUT
private extension QuitControllerTests {
    func makeSUT(
        confirmation: QuitConfirmation? = .init(title: "Quit?", message: "Work is running."),
        isConfirmed: Bool = false
    ) -> (sut: QuitController, delegate: MockDelegate) {
        let delegate = MockDelegate(confirmation: confirmation, isConfirmed: isConfirmed)
        let sut = QuitController(
            confirmation: delegate.makeConfirmation,
            isConfirmed: delegate.ask,
            terminate: { delegate.onTerminate() }
        )
        delegate.onTerminate = { [weak sut] in _ = sut?.terminateReply() }
        return (sut, delegate)
    }
}
#endif
