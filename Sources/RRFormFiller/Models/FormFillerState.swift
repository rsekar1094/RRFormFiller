//
//  FormFillerState.swift
//  RRFormFiller
//
//  Created by Rajasekhar on 26/09/25.
//

import Foundation

// MARK: - Form Filler State

/// Represents the current state of the FormFiller
public enum FormFillerState: Equatable {
    case idle
    case listening
    case processing
    case error(FormFillerError)
    case completed
    
    public static func == (lhs: FormFillerState, rhs: FormFillerState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.listening, .listening), (.processing, .processing), (.completed, .completed):
            return true
        case (.error(let lhsError), .error(let rhsError)):
            return lhsError.localizedDescription == rhsError.localizedDescription
        default:
            return false
        }
    }
}

// MARK: - Form Filler Actions

/// Represents possible actions in the FormFiller
public enum FormFillerAction {
    case startSession
    case startListening
    case stopListening
    case processText
    case retry
    case reset
    case endSession
}

// MARK: - State Extensions

public extension FormFillerState {
    
    /// Returns a human-readable description of the state
    var description: String {
        switch self {
        case .idle:
            return "Ready"
        case .listening:
            return "Listening"
        case .processing:
            return "Processing"
        case .error(let error):
            return "Error: \(error.localizedDescription)"
        case .completed:
            return "Completed"
        }
    }
    
    /// Returns true if the state represents an active operation
    var isActive: Bool {
        switch self {
        case .listening, .processing:
            return true
        default:
            return false
        }
    }
    
    /// Returns true if the state represents an error condition
    var isError: Bool {
        if case .error = self {
            return true
        }
        return false
    }
    
    /// Returns the associated error if the state is an error state
    var error: FormFillerError? {
        if case .error(let error) = self {
            return error
        }
        return nil
    }
}
