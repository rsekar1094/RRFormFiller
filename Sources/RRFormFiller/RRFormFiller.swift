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
public struct RRFormFiller {
    
    /// Creates a new FormFillerManager instance
    /// - Parameter delegate: Optional delegate to receive callbacks
    /// - Returns: A new FormFillerManager instance
    @MainActor
    public static func createManager() -> FormFillerManager {
        return FormFillerManager()
    }
    
    /// Creates a sample set of questions for testing
    /// - Returns: An array of sample questions
    public static func createSampleQuestions() -> [Question] {
        return [
            Question(questionText: "What is your full name?", keyword: "Name"),
            Question(questionText: "How old are you?", keyword: "Age"),
            Question(questionText: "What city do you live in?", keyword: "City", answerNote: "Take City as input and then before assigning it do a quick reverse geocoding to find lattitude, longitude and assign answer in format as city, lat - lng"),
            Question(questionText: "What is your occupation?", keyword: "Job"),
            Question(questionText: "What is your email address?", keyword: "Email")
        ]
    }
}

// All public types are available through the module import
