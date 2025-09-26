//
//  FormFillerDelegate.swift
//  RRFormFiller
//
//  Created by Rajasekhar on 26/09/25.
//

import Foundation

// MARK: - Form Filler Delegate Protocol

/// Protocol for receiving callbacks from the FormFillerManager
public protocol FormFillerDelegate: AnyObject {
    /// Called when a question is successfully answered
    func formFiller(_ formFiller: FormFillerManager, didAnswerQuestion question: Question)
    
    /// Called when the session is completed
    func formFiller(_ formFiller: FormFillerManager, didCompleteSession session: FormSession)
    
    /// Called when speech recognition starts
    func formFillerDidStartListening(_ formFiller: FormFillerManager)
    
    /// Called when speech recognition stops
    func formFillerDidStopListening(_ formFiller: FormFillerManager)
    
    /// Called when an error occurs
    func formFiller(_ formFiller: FormFillerManager, didEncounterError error: FormFillerError)
    
    /// Called when speech is recognized and converted to text
    func formFiller(_ formFiller: FormFillerManager, didRecognizeSpeech text: String)
}

// MARK: - Error Types

public enum FormFillerError: Error, LocalizedError, Hashable {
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
            return "Failed to map response to any question"
        case .sessionNotFound:
            return "Form session not found"
        }
    }
}
