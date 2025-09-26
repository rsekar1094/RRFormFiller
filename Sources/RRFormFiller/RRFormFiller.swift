//
//  RRFormFiller.swift
//  RRFormFiller
//
//  Created by Rajasekhar on 26/09/25.
//

import Foundation

// MARK: - Public API

/// Main entry point for the RRFormFiller package
/// This file re-exports all public APIs for easy access
@available(iOS 15.0, *)
public struct RRFormFiller {
    
    /// Creates a new FormFillerManager instance
    /// - Parameter delegate: Optional delegate to receive callbacks
    /// - Returns: A new FormFillerManager instance
    @MainActor
    public static func createManager(delegate: FormFillerDelegate? = nil) -> FormFillerManager {
        return FormFillerManager(delegate: delegate)
    }
    
    /// Creates a sample set of questions for testing
    /// - Returns: An array of sample questions
    public static func createSampleQuestions() -> [Question] {
        return [
            Question(questionText: "What is your full name?", keyword: "Name"),
            Question(questionText: "How old are you?", keyword: "Age"),
            Question(questionText: "What city do you live in?", keyword: "City"),
            Question(questionText: "What is your occupation?", keyword: "Job"),
            Question(questionText: "What is your email address?", keyword: "Email")
        ]
    }
}

// All public types are available through the module import
