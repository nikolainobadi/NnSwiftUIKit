import Foundation
import Observation

@MainActor
@Observable
public final class NnErrorHandlingContext {
    private var activeLoadingCount = 0
    var currentAlert: NnErrorAlert?

    var isLoading: Bool {
        return activeLoadingCount > 0
    }

    var showingAlert: Bool {
        return currentAlert != nil
    }
}


// MARK: - Display Data
extension NnErrorHandlingContext {
    var alertTitle: String {
        return currentAlert?.title ?? "Error"
    }
    
    var alertMessage: String {
        return currentAlert?.message ?? "Something went wrong."
    }
}


// MARK: - Alert
extension NnErrorHandlingContext {
    func dismissAlert() {
        currentAlert = nil
    }
}


// MARK: - Action
public extension NnErrorHandlingContext {
    func performAction(hideLoadingIndicator: Bool, action: @escaping () async throws -> Void) {
        Task {
            configureLoading(isLoading: true, hideLoadingIndicator: hideLoadingIndicator)
            
            do {
                try await action()
            } catch {
                currentAlert = .init(error: error)
            }
            
            configureLoading(isLoading: false, hideLoadingIndicator: hideLoadingIndicator)
        }
    }
}


// MARK: - Private Methods
private extension NnErrorHandlingContext {
    func configureLoading(isLoading: Bool, hideLoadingIndicator: Bool) {
        if !hideLoadingIndicator {
            activeLoadingCount += isLoading ? 1 : -1
        }
    }
}
