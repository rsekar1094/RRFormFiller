//
//  LLMModels.swift
//  RRFormFiller
//
//  Created by Rajasekhar on 28/09/25.
//

import FoundationModels

@available(iOS 26.0, *)
@Generable
struct QuestionAssistantData {
    @Guide(description: "Only matched Answers extracted from prompt which mapped to relevant question")
    let matchedAnswers: [QuestionAnswerData]
    
    @Guide(description: "Generate on step 1: List of key information extracted from the prompt")
    let keyInformation: [String]
}

@available(iOS 26.0, *)
@Generable
struct QuestionAnswerData: Equatable {
    let questionId: String
    let answer: String?
}
