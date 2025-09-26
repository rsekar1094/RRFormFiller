//
//  StateManagement.swift
//  RRFormFiller
//
//  Created by Rajasekhar on 26/09/25.
//

import Foundation
import Combine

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

// MARK: - State Manager

/// Manages the state transitions for FormFiller operations
@available(iOS 15.0, *)
@MainActor
public class FormFillerStateManager: ObservableObject {
    
    // MARK: - Published Properties
    @Published public private(set) var currentState: FormFillerState = .idle
    @Published public private(set) var stateHistory: [FormFillerState] = []
    @Published public private(set) var lastStateChange: Date = Date()
    
    // MARK: - Private Properties
    private let maxHistorySize = 10
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Public Methods
    
    /// Transitions to a new state
    /// - Parameter newState: The new state to transition to
    public func transition(to newState: FormFillerState) {
        let previousState = currentState
        currentState = newState
        lastStateChange = Date()
        
        // Add to history
        addToHistory(newState)
        
        // Log state transition
        logStateTransition(from: previousState, to: newState)
    }
    
    /// Returns to the previous state if possible
    public func revertToPreviousState() {
        guard stateHistory.count > 1 else { return }
        
        let previousState = stateHistory[stateHistory.count - 2]
        transition(to: previousState)
    }
    
    /// Clears the state history
    public func clearHistory() {
        stateHistory.removeAll()
    }
    
    /// Returns true if the current state allows the given action
    public func canPerformAction(_ action: FormFillerAction) -> Bool {
        switch (currentState, action) {
        case (.idle, .startListening), (.idle, .startSession):
            return true
        case (.listening, .stopListening):
            return true
        case (.processing, .stopListening):
            return true
        case (.error, .retry), (.error, .reset):
            return true
        case (.completed, .startSession), (.completed, .reset):
            return true
        default:
            return false
        }
    }
    
    // MARK: - Private Methods
    
    private func addToHistory(_ state: FormFillerState) {
        stateHistory.append(state)
        
        // Limit history size
        if stateHistory.count > maxHistorySize {
            stateHistory.removeFirst()
        }
    }
    
    private func logStateTransition(from previousState: FormFillerState, to newState: FormFillerState) {
        print("🔄 State transition: \(previousState) → \(newState)")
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
