//
//  FormSession.swift
//  RRFormFiller
//
//  Created by Rajasekhar on 26/09/25.
//

import Foundation

// MARK: - Form Session Model

/// Represents the current state of a form filling session
public struct FormSession: Codable {
    public let id: UUID
    public let questions: [Question]
    public let createdAt: Date
    public var completedAt: Date?
    
    public init(id: UUID = UUID(), questions: [Question], createdAt: Date = Date(), completedAt: Date? = nil) {
        self.id = id
        self.questions = questions
        self.createdAt = createdAt
        self.completedAt = completedAt
    }
    
    /// Returns all unanswered questions
    public var unansweredQuestions: [Question] {
        return questions.filter { !$0.isAnswered }
    }
    
    /// Returns all answered questions
    public var answeredQuestions: [Question] {
        return questions.filter { $0.isAnswered }
    }
    
    /// Returns the completion percentage (0.0 to 1.0)
    public var completionPercentage: Double {
        guard !questions.isEmpty else { return 0.0 }
        return Double(answeredQuestions.count) / Double(questions.count)
    }
    
    /// Returns true if all questions have been answered
    public var isComplete: Bool {
        return unansweredQuestions.isEmpty
    }
}
