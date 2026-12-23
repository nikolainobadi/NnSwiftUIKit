#if os(macOS)
import AppKit
import Testing
@testable import NnSwiftUIKit

@MainActor
struct CloseButtonViewModifierTests {
    @Test
    func `Clicking the close button runs the action`() throws {
        let (sut, window, delegate) = makeSUT()
        let closeButton = try #require(window.standardWindowButton(.closeButton))

        window.contentView?.addSubview(sut)
        closeButton.performClick(nil)

        #expect(delegate.closeCount == 1)
    }

    @Test
    func `Asking the window to close runs the action`() {
        let (sut, window, delegate) = makeSUT()

        window.contentView?.addSubview(sut)
        window.performClose(nil)

        #expect(delegate.closeCount == 1)
    }
}


// MARK: - Restoring the Close Button
extension CloseButtonViewModifierTests {
    @Test
    func `Removing the view restores the original close behavior`() throws {
        let result = makeSUT()
        let closeButton = try #require(result.window.standardWindowButton(.closeButton))
        let originalTarget = try #require(closeButton.target)
        let originalAction = try #require(closeButton.action)

        result.window.contentView?.addSubview(result.sut)
        try #require(closeButton.target === result.sut)
        result.sut.removeFromSuperview()

        #expect(closeButton.target === originalTarget)
        #expect(closeButton.action == originalAction)
    }

    @Test
    func `Removing the view leaves a target set by something else alone`() throws {
        let (sut, window, delegate) = makeSUT()
        let closeButton = try #require(window.standardWindowButton(.closeButton))

        window.contentView?.addSubview(sut)
        closeButton.target = delegate
        sut.removeFromSuperview()

        #expect(closeButton.target === delegate)
    }

    @Test
    func `Swapping views runs the new action, then restores the original close behavior`() throws {
        let old = makeSUT()
        let new = makeSUT()
        let window = old.window
        let closeButton = try #require(window.standardWindowButton(.closeButton))
        let originalTarget = try #require(closeButton.target)
        let originalAction = try #require(closeButton.action)

        window.contentView?.addSubview(old.sut)
        window.contentView?.addSubview(new.sut)
        old.sut.removeFromSuperview()
        closeButton.performClick(nil)

        #expect(old.delegate.closeCount == 0)
        #expect(new.delegate.closeCount == 1)

        new.sut.removeFromSuperview()

        #expect(closeButton.target === originalTarget)
        #expect(closeButton.action == originalAction)
    }

    @Test
    func `Removing the view restores a close button the window has recreated`() throws {
        let result = makeSUT()
        let window = result.window
        let originalButton = try #require(window.standardWindowButton(.closeButton))
        let originalTarget = try #require(originalButton.target)
        let originalAction = try #require(originalButton.action)

        window.contentView?.addSubview(result.sut)
        window.styleMask.remove(.titled)
        window.styleMask.insert(.titled)
        result.sut.removeFromSuperview()

        let recreatedButton = try #require(window.standardWindowButton(.closeButton))
        #expect(recreatedButton.target === originalTarget)
        #expect(recreatedButton.action == originalAction)
    }
}


// MARK: - Mocks
private extension CloseButtonViewModifierTests {
    final class MockDelegate {
        private(set) var closeCount = 0

        func close() {
            closeCount += 1
        }
    }
}


// MARK: - SUT
private extension CloseButtonViewModifierTests {
    func makeSUT() -> (sut: CloseButtonOverride.WindowView, window: NSWindow, delegate: MockDelegate) {
        let delegate = MockDelegate()
        let sut = CloseButtonOverride.WindowView(closeAction: delegate.close)
        let window = NSWindow(
            contentRect: .init(x: 0, y: 0, width: 200, height: 200),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: true
        )
        window.isReleasedWhenClosed = false
        return (sut, window, delegate)
    }
}
#endif
