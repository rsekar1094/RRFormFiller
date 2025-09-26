//
//  Question.swift
//  RRFormFiller
//
//  Created by Rajasekhar on 26/09/25.
//

import Foundation

// MARK: - Question Model

/// Represents a single question in the form
public struct Question: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let questionText: String
    public let keyword: String
    public var answer: String?
    public let answerNote: String?
    
    public init(id: UUID = UUID(), questionText: String, keyword: String, answer: String? = nil, answerNote: String? = nil) {
        self.id = id
        self.questionText = questionText
        self.keyword = keyword
        self.answer = answer
        self.answerNote = answerNote
    }
    
    /// Returns true if this question has been answered
    public var isAnswered: Bool {
        return answer != nil && !answer!.isEmpty
    }
}
