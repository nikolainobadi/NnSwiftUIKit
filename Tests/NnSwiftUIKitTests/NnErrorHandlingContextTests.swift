import Testing
@testable import NnSwiftUIKit

@MainActor
struct NnErrorHandlingContextTests {
    @Test("A thrown error sets currentAlert and showingAlert")
    func thrownErrorShowsAlert() async {
        let sut = NnErrorHandlingContext()

        sut.performAction(hideLoadingIndicator: false) { throw PlainError() }
        await waitUntil { sut.currentAlert != nil && !sut.isLoading }

        #expect(sut.currentAlert != nil)
        #expect(sut.showingAlert)
    }

    @Test("A thrown NnDisplayableError supplies the alert title and message")
    func displayableErrorSuppliesText() async {
        let sut = NnErrorHandlingContext()

        sut.performAction(hideLoadingIndicator: false) { throw DisplayableError() }
        await waitUntil { sut.currentAlert != nil && !sut.isLoading }

        #expect(sut.alertTitle == DisplayableError.expectedTitle)
        #expect(sut.alertMessage == DisplayableError.expectedMessage)
    }

    @Test("dismissAlert clears currentAlert and showingAlert")
    func dismissAlertClearsAlert() async {
        let sut = NnErrorHandlingContext()

        sut.performAction(hideLoadingIndicator: false) { throw PlainError() }
        await waitUntil { sut.currentAlert != nil && !sut.isLoading }
        sut.dismissAlert()

        #expect(sut.currentAlert == nil)
        #expect(!sut.showingAlert)
    }

    @Test("After dismissAlert, the alert title and message fall back to defaults")
    func dismissAlertRestoresDefaultText() async {
        let sut = NnErrorHandlingContext()

        sut.performAction(hideLoadingIndicator: false) { throw DisplayableError() }
        await waitUntil { sut.currentAlert != nil && !sut.isLoading }
        sut.dismissAlert()

        #expect(sut.alertTitle == "Error")
        #expect(sut.alertMessage == "Something went wrong.")
    }

    @Test("isLoading is true during the action and false after it")
    func loadingIndicatorWrapsAction() async {
        let sut = NnErrorHandlingContext()
        let (gate, release) = AsyncStream<Void>.makeStream()

        sut.performAction(hideLoadingIndicator: false) {
            for await _ in gate { break }
        }
        await waitUntil { sut.isLoading }

        #expect(sut.isLoading)

        release.yield()
        await waitUntil { !sut.isLoading }

        #expect(!sut.isLoading)
    }

    @Test("hideLoadingIndicator keeps isLoading false")
    func hiddenLoadingIndicatorStaysFalse() async {
        let sut = NnErrorHandlingContext()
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

    @Test("A successful action leaves currentAlert nil")
    func successfulActionShowsNoAlert() async {
        let sut = NnErrorHandlingContext()
        var didRun = false

        sut.performAction(hideLoadingIndicator: false) { didRun = true }
        await waitUntil { didRun && !sut.isLoading }

        #expect(didRun)
        #expect(sut.currentAlert == nil)
        #expect(!sut.showingAlert)
    }
}


// MARK: - Helpers
private extension NnErrorHandlingContextTests {
    /// Yields to the main actor until `condition` holds, so the context's unstructured `Task` can finish.
    func waitUntil(maxYields: Int = 1_000, _ condition: () -> Bool) async {
        for _ in 0..<maxYields {
            if condition() {
                return
            }

            await Task.yield()
        }

        Issue.record("Condition was not met after \(maxYields) yields")
    }
}

private struct PlainError: Error { }

private struct DisplayableError: NnDisplayableError {
    static let expectedTitle = "Custom Title"
    static let expectedMessage = "Custom message"

    var title: String { Self.expectedTitle }
    var message: String { Self.expectedMessage }
}
