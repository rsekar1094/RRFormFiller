//
//  LLMService.swift
//  RRFormFiller
//
//  Created by Rajasekhar on 26/09/25.
//

import Foundation

// MARK: - LLM Service

/// Service for processing text with iOS 26 LLM APIs
public final class LLMService: @unchecked Sendable {
    
    public init() {}
    
    public func mapResponseToQuestion(_ response: String, questions: [Question]) async throws -> Question {
        // This is a placeholder implementation
        // In iOS 26, you would use the actual LLM APIs here
        // For now, we'll implement a simple keyword matching approach
        
        let responseLowercased = response.lowercased()
        
        // Try to find a question that matches based on keywords
        for question in questions {
            let keywordLowercased = question.keyword.lowercased()
            let questionTextLowercased = question.questionText.lowercased()
            
            // Check if the response contains the keyword or relates to the question
            if responseLowercased.contains(keywordLowercased) ||
               isResponseRelatedToQuestion(response: responseLowercased, question: questionTextLowercased) {
                return question
            }
        }
        
        throw FormFillerError.questionMappingFailed
    }
    
    private func isResponseRelatedToQuestion(response: String, question: String) -> Bool {
        // Simple heuristic matching - in a real implementation, this would use LLM
        let questionWords = Set(question.components(separatedBy: .whitespacesAndNewlines))
        let responseWords = Set(response.components(separatedBy: .whitespacesAndNewlines))
        
        // Check for common words between question and response
        let commonWords = questionWords.intersection(responseWords)
        return commonWords.count > 0
    }
}
