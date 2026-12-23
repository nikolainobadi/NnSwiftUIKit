import Testing
@testable import NnSwiftUIKit

@MainActor
struct NnErrorHandlingContextTests {
    @Test
    func `A thrown error sets currentAlert`() async throws {
        let sut = makeSUT()

        sut.performAction(hideLoadingIndicator: false) { throw PlainError() }
        try #require(await waitUntil { sut.currentAlert != nil && !sut.isLoading })

        #expect(sut.currentAlert != nil)
    }

    @Test
    func `A thrown error sets showingAlert`() async throws {
        let sut = makeSUT()

        sut.performAction(hideLoadingIndicator: false) { throw PlainError() }
        try #require(await waitUntil { sut.currentAlert != nil && !sut.isLoading })

        #expect(sut.showingAlert)
    }

    @Test
    func `A thrown NnDisplayableError supplies the alert title and message`() async throws {
        let sut = makeSUT()

        sut.performAction(hideLoadingIndicator: false) { throw DisplayableError() }
        try #require(await waitUntil { sut.currentAlert != nil && !sut.isLoading })

        #expect(sut.alertTitle == DisplayableError.expectedTitle)
        #expect(sut.alertMessage == DisplayableError.expectedMessage)
    }

    @Test
    func `A successful action runs`() async throws {
        let sut = makeSUT()
        var didRun = false

        sut.performAction(hideLoadingIndicator: false) { didRun = true }
        try #require(await waitUntil { didRun && !sut.isLoading })

        #expect(didRun)
    }

    @Test
    func `A successful action leaves currentAlert nil`() async throws {
        let sut = makeSUT()
        var didRun = false

        sut.performAction(hideLoadingIndicator: false) { didRun = true }
        try #require(await waitUntil { didRun && !sut.isLoading })

        #expect(sut.currentAlert == nil)
    }

    @Test
    func `A successful action leaves showingAlert false`() async throws {
        let sut = makeSUT()
        var didRun = false

        sut.performAction(hideLoadingIndicator: false) { didRun = true }
        try #require(await waitUntil { didRun && !sut.isLoading })

        #expect(!sut.showingAlert)
    }
}


// MARK: - Dismissing the Alert
extension NnErrorHandlingContextTests {
    @Test
    func `Dismissing the alert hides it`() async throws {
        let sut = makeSUT()

        sut.performAction(hideLoadingIndicator: false) { throw PlainError() }
        try #require(await waitUntil { sut.currentAlert != nil && !sut.isLoading })
        sut.dismissAlert()

        #expect(sut.currentAlert == nil)
        #expect(!sut.showingAlert)
    }

    @Test
    func `Dismissing the alert restores the default title and message`() async throws {
        let sut = makeSUT()

        sut.performAction(hideLoadingIndicator: false) { throw DisplayableError() }
        try #require(await waitUntil { sut.currentAlert != nil && !sut.isLoading })
        sut.dismissAlert()

        #expect(sut.alertTitle == "Error")
        #expect(sut.alertMessage == "Something went wrong.")
    }
}


// MARK: - Loading Indicator
extension NnErrorHandlingContextTests {
    @Test
    func `The loading indicator shows while the action runs`() async throws {
        let sut = makeSUT()
        let (gate, release) = AsyncStream<Void>.makeStream()
        defer { release.finish() }

        sut.performAction(hideLoadingIndicator: false) {
            for await _ in gate { break }
        }
        try #require(await waitUntil { sut.isLoading })

        #expect(sut.isLoading)
    }

    @Test
    func `The loading indicator hides once the action finishes`() async throws {
        let sut = makeSUT()
        let (gate, release) = AsyncStream<Void>.makeStream()

        sut.performAction(hideLoadingIndicator: false) {
            for await _ in gate { break }
        }
        try #require(await waitUntil { sut.isLoading })
        release.yield()
        try #require(await waitUntil { !sut.isLoading })

        #expect(!sut.isLoading)
    }

    @Test
    func `The loading indicator stays visible while another action is still running`() async {
        let sut = makeSUT()
        let (firstGate, releaseFirst) = AsyncStream<Void>.makeStream()
        let (secondGate, releaseSecond) = AsyncStream<Void>.makeStream()
        let (secondStarted, markSecondStarted) = AsyncStream<Void>.makeStream()
        let (firstFinished, markFirstFinished) = AsyncStream<Void>.makeStream()
        defer { releaseSecond.finish() }

        sut.performAction(hideLoadingIndicator: false) {
            for await _ in firstGate { break }
            markFirstFinished.yield()
        }
        sut.performAction(hideLoadingIndicator: false) {
            markSecondStarted.yield()
            for await _ in secondGate { break }
        }
        for await _ in secondStarted { break }
        releaseFirst.yield()
        for await _ in firstFinished { break }
        await Task.yield()

        #expect(sut.isLoading)
    }

    @Test
    func `The loading indicator hides once all overlapping actions finish`() async throws {
        let sut = makeSUT()
        let (firstGate, releaseFirst) = AsyncStream<Void>.makeStream()
        let (secondGate, releaseSecond) = AsyncStream<Void>.makeStream()
        let (secondStarted, markSecondStarted) = AsyncStream<Void>.makeStream()
        let (firstFinished, markFirstFinished) = AsyncStream<Void>.makeStream()

        sut.performAction(hideLoadingIndicator: false) {
            for await _ in firstGate { break }
            markFirstFinished.yield()
        }
        sut.performAction(hideLoadingIndicator: false) {
            markSecondStarted.yield()
            for await _ in secondGate { break }
        }
        for await _ in secondStarted { break }
        releaseFirst.yield()
        for await _ in firstFinished { break }
        releaseSecond.yield()
        try #require(await waitUntil { !sut.isLoading })

        #expect(!sut.isLoading)
    }

    @Test
    func `A hidden loading indicator never shows during the action`() async {
        let sut = makeSUT()
        let (gate, release) = AsyncStream<Void>.makeStream()
        let (started, markStarted) = AsyncStream<Void>.makeStream()
        let (finished, markFinished) = AsyncStream<Void>.makeStream()

        sut.performAction(hideLoadingIndicator: true) {
            markStarted.yield()
            for await _ in gate { break }
            markFinished.yield()
        }
        for await _ in started { break }

        #expect(!sut.isLoading)

        release.yield()
        for await _ in finished { break }
        await Task.yield()

        #expect(!sut.isLoading)
    }
}


// MARK: - Helpers
private extension NnErrorHandlingContextTests {
    /// Yields to the main actor until `condition` holds, so the context's unstructured `Task` can finish.
    /// - Returns: `true` if `condition` held within `maxYields` yields, otherwise `false`.
    func waitUntil(maxYields: Int = 1_000, _ condition: () -> Bool) async -> Bool {
        for _ in 0..<maxYields {
            if condition() {
                return true
            }

            await Task.yield()
        }

        return false
    }
}


// MARK: - Test Doubles
private extension NnErrorHandlingContextTests {
    struct PlainError: Error { }

    struct DisplayableError: NnDisplayableError {
        static let expectedTitle = "Custom Title"
        static let expectedMessage = "Custom message"

        var title: String { Self.expectedTitle }
        var message: String { Self.expectedMessage }
    }
}


// MARK: - SUT
private extension NnErrorHandlingContextTests {
    func makeSUT() -> NnErrorHandlingContext {
        return NnErrorHandlingContext()
    }
}
