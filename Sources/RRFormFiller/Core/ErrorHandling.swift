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
