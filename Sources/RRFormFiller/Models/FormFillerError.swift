//
//  FormFillerError.swift
//  RRFormFiller
//
//  Created by Rajasekhar on 26/09/25.
//

import Foundation

// MARK: - Form Filler Error Types

/// Errors that can occur during form filling operations
public enum FormFillerError: Error, LocalizedError, Equatable {
    case speechRecognitionNotAvailable
    case speechRecognitionDenied
    case audioSessionError
    case llmProcessingError(String)
    case questionMappingFailed
    case sessionNotFound
    
    public var errorDescription: String? {
        switch self {
        case .speechRecognitionNotAvailable:
            return "Speech recognition is not available on this device"
        case .speechRecognitionDenied:
            return "Speech recognition permission was denied"
        case .audioSessionError:
            return "Failed to configure audio session"
        case .llmProcessingError(let message):
            return "LLM processing error: \(message)"
        case .questionMappingFailed:
            return "Failed to map response to a question"
        case .sessionNotFound:
            return "No active form session found"
        }
    }
    
    public var failureReason: String? {
        switch self {
        case .speechRecognitionNotAvailable:
            return "Device does not support speech recognition"
        case .speechRecognitionDenied:
            return "User denied speech recognition permission"
        case .audioSessionError:
            return "Audio session configuration failed"
        case .llmProcessingError(let message):
            return "LLM service error: \(message)"
        case .questionMappingFailed:
            return "Could not match user response to any question"
        case .sessionNotFound:
            return "No form session is currently active"
        }
    }
    
    public var recoverySuggestion: String? {
        switch self {
        case .speechRecognitionNotAvailable:
            return "Use a device that supports speech recognition"
        case .speechRecognitionDenied:
            return "Enable speech recognition in device settings"
        case .audioSessionError:
            return "Check microphone permissions and device audio settings"
        case .llmProcessingError:
            return "Try rephrasing your response or check your connection"
        case .questionMappingFailed:
            return "Try including the question keyword in your response"
        case .sessionNotFound:
            return "Start a new form session"
        }
    }
}
