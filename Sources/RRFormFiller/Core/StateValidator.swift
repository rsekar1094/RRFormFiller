//
//  StateValidator.swift
//  RRFormFiller
//
//  Created by Rajasekhar on 26/09/25.
//

import Foundation

// MARK: - State Validation

/// Validates state transitions and provides feedback
public struct StateValidator {
    
    /// Validates a state transition
    /// - Parameters:
    ///   - from: The current state
    ///   - to: The target state
    /// - Returns: A validation result
    public static func validateTransition(from currentState: FormFillerState, to targetState: FormFillerState) -> ValidationResult {
        
        switch (currentState, targetState) {
        case (.idle, .listening), (.idle, .processing):
            return .valid
        case (.listening, .processing), (.listening, .idle):
            return .valid
        case (.processing, .idle), (.processing, .listening):
            return .valid
        case (_, .error):
            return .valid // Error can occur from any state
        case (.completed, .idle):
            return .valid
        case (.error, .idle), (.error, .listening):
            return .valid
        default:
            return .invalid("Invalid transition from \(currentState) to \(targetState)")
        }
    }
}

// MARK: - Validation Result

public enum ValidationResult {
    case valid
    case invalid(String)
    
    public var isValid: Bool {
        if case .valid = self {
            return true
        }
        return false
    }
    
    public var errorMessage: String? {
        if case .invalid(let message) = self {
            return message
        }
        return nil
    }
}
