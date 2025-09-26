//
//  ErrorHandling.swift
//  RRFormFiller
//
//  Created by Rajasekhar on 26/09/25.
//

import Foundation

// MARK: - Error Handling Utilities

/// Enhanced error handling for FormFiller operations
public extension FormFillerError {
    
    /// Returns a user-friendly error message
    var userFriendlyMessage: String {
        switch self {
        case .speechRecognitionNotAvailable:
            return "Voice recognition is not available. Please check your device settings."
        case .speechRecognitionDenied:
            return "Voice recognition permission is required. Please enable it in Settings."
        case .audioSessionError:
            return "Unable to access microphone. Please check your device settings."
        case .llmProcessingError(let message):
            return "Unable to process your response: \(message)"
        case .questionMappingFailed:
            return "Could not match your response to any question. Please try again."
        case .sessionNotFound:
            return "No active form session found. Please start a new session."
        }
    }
    
    /// Returns whether the error is recoverable
    var isRecoverable: Bool {
        switch self {
        case .speechRecognitionNotAvailable, .speechRecognitionDenied, .audioSessionError:
            return false
        case .llmProcessingError, .questionMappingFailed, .sessionNotFound:
            return true
        }
    }
    
    /// Returns suggested recovery actions
    var recoveryActions: [String] {
        switch self {
        case .speechRecognitionNotAvailable:
            return ["Check device compatibility", "Restart the app"]
        case .speechRecognitionDenied:
            return ["Go to Settings > Privacy & Security > Speech Recognition", "Enable speech recognition for this app"]
        case .audioSessionError:
            return ["Check microphone permissions", "Restart the app", "Check device audio settings"]
        case .llmProcessingError:
            return ["Try speaking more clearly", "Try rephrasing your answer", "Check your internet connection"]
        case .questionMappingFailed:
            return ["Try including the question keyword in your answer", "Speak more clearly", "Try a different phrasing"]
        case .sessionNotFound:
            return ["Start a new form session"]
        }
    }
}

// MARK: - Result Type for Better Error Handling

/// Result type for FormFiller operations
public typealias FormFillerResult<T> = Result<T, FormFillerError>

/// Extension for Result to provide convenient methods
public extension Result where Failure == FormFillerError {
    
    /// Returns the success value or throws the error
    func get() throws -> Success {
        switch self {
        case .success(let value):
            return value
        case .failure(let error):
            throw error
        }
    }
    
    /// Returns the success value or a default value
    func getOrElse(_ defaultValue: Success) -> Success {
        switch self {
        case .success(let value):
            return value
        case .failure:
            return defaultValue
        }
    }
}

// MARK: - Error Recovery Manager

/// Manages error recovery strategies
public final class ErrorRecoveryManager: @unchecked Sendable {
    
    private var retryCount: [FormFillerError: Int] = [:]
    private let maxRetries = 3
    
    /// Attempts to recover from an error
    /// - Parameters:
    ///   - error: The error to recover from
    ///   - retryAction: The action to retry
    /// - Returns: A result indicating success or failure
    public func attemptRecovery<T: Sendable>(
        from error: FormFillerError,
        retryAction: @MainActor () async throws -> T
    ) async -> FormFillerResult<T> {
        
        // Check if error is recoverable
        guard error.isRecoverable else {
            return .failure(error)
        }
        
        // Check retry count
        let currentRetries = retryCount[error] ?? 0
        guard currentRetries < maxRetries else {
            retryCount.removeValue(forKey: error)
            return .failure(error)
        }
        
        // Increment retry count
        retryCount[error] = currentRetries + 1
        
        // Attempt recovery
        do {
            let result = try await retryAction()
            retryCount.removeValue(forKey: error)
            return .success(result)
        } catch {
            if let formFillerError = error as? FormFillerError {
                return .failure(formFillerError)
            } else {
                return .failure(.llmProcessingError(error.localizedDescription))
            }
        }
    }
    
    /// Resets retry count for a specific error
    public func resetRetryCount(for error: FormFillerError) {
        retryCount.removeValue(forKey: error)
    }
    
    /// Resets all retry counts
    public func resetAllRetryCounts() {
        retryCount.removeAll()
    }
}
