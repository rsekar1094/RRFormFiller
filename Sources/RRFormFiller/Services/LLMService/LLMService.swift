//
//  LLMService.swift
//  RRFormFiller
//
//  Created by Rajasekhar on 26/09/25.
//

import Foundation
import FoundationModels
import Combine

// MARK: - LLM Service
protocol LLMService {
    func awaitProcessingCompletion() async
    func processStreamingInput(for text: String, with questions: [Question]) async throws -> LLMResponse
    func processFinalInput(for text: String, with questions: [Question]) async throws -> LLMResponse
}

struct LLMResponse {
    let extractedAnswers: [String: String?]
}

/// Service for processing text with iOS 26 LLM APIs
@available(iOS 26.0, *)
final class InBuiltLLMService: LLMService, @unchecked Sendable {
    
    let session: LanguageModelSession
    let isProcessing: CurrentValueSubject<Bool, Never> = .init(false)
    let config: Config
    
    init() {
        let config = Config()
        session = .init(instructions: config.instructions)
        self.config = config
    }
    
    func processFinalInput(for text: String, with questions: [Question]) async throws -> LLMResponse {
        print("processFinalInput \(text)")
        return try await extractAnswers(for: text, with: questions, mode: .final)
    }
    
    func processStreamingInput(for text: String, with questions: [Question]) async throws -> LLMResponse {
        print("processStreamingInput \(text)")
        return try await extractAnswers(for: text, with: questions, mode: .streaming)
    }
    
    func awaitProcessingCompletion() async {
        // If already false, return immediately
        if isProcessing.value == false {
            return
        }
        
        // Otherwise, wait until it changes to false
        for await value in isProcessing.values {
            if value == false {
                break
            }
        }
    }

}

@available(iOS 26.0, *)
private extension InBuiltLLMService {
    func extractAnswers(for text: String, with questions: [Question], mode: Mode) async throws -> LLMResponse {
        guard !isProcessing.value else {
            throw LLMError.alreadyResponding
        }
        
        isProcessing.send(true)
        
        let prompt = getPrompt(for: text, with: questions, mode: mode)
        let options = generationOptions(for: mode)

        let response = try await session.respond(to: prompt, generating: QuestionAssistantData.self, options: options)
        isProcessing.send(false)
        
        let userTextInLowerCase = text.lowercased()
        var answers: [String: String?] = response.content.matchedAnswers.reduce(into: [:]) { result, data in
            if let answer = data.answer, userTextInLowerCase.contains(answer.lowercased()) {
                result[data.questionId] = data.answer
            }
        }
        
        if mode == .streaming {
            questions.filter { $0.isAnswered }.forEach {
                answers[$0.id.uuidString] = $0.answer
            }
        }
        
        return LLMResponse(extractedAnswers: answers)
    }
    
    func getPrompt(for text: String, with questions: [Question], mode: Mode) -> String {
        let questionInfo: String
        switch mode {
        case .streaming:
            questionInfo = questions.filter { !$0.isAnswered }.map {
                $0.streamingLLMInfo
            }.joined(separator: "\n")
        case .final:
            questionInfo = questions.map {
                $0.finalLLMInfo
            }.joined(separator: "\n")
        }
       
        return """
        Questions: (Format "\(questionFormat(for: mode))")
        \(questionInfo)

        Updated Speech:
        "\(text)"
        """
    }
    
    func questionFormat(for mode: Mode) -> String {
        switch mode {
        case .streaming:
            return "questionId | question | answerNote (optional) | answer (if already extracted)"
        case .final:
            return "questionId | question | answerNote (optional)"
        }
    }
    
    func generationOptions(for mode: Mode) -> GenerationOptions {
        switch mode {
        case .streaming:
            GenerationOptions(
                sampling: .random(top: 1)
            )
        case .final:
            GenerationOptions(
                sampling: .greedy
            )
        }
    }
}

@available(iOS 26.0, *)
extension InBuiltLLMService {
    enum Mode {
        case streaming
        case final
    }
    
    struct Config {
        let instructions: String = """
        Your job is to fills a form by extracting answers from a live speech-to-text prompt.

        Steps:
        1. Extract key and core information from the prompt as keyInformation in the format:
           ["<Key param> - <Core Value>"]

        2. Using only the extracted keyInformation, answer the unanswered questions mapping with their questionId
           - Values must be the clean, validated core answer.
           - Do not reuse the same fragment across multiple answers.
           - If no valid match, skip that question (do not insert it at all).
           - ***Do not guess, assume, or invent answers***.
           - Do not fill answer with any random strings.
        """
    }
}


enum LLMError: Error {
    case alreadyResponding
}

private extension Question {
    var streamingLLMInfo: String {
        return id.uuidString + " | " + questionText + " | " + (answerNote ?? "") + " | " + (answer ?? "")
    }
    
    var finalLLMInfo: String {
        return id.uuidString + " | " + questionText + " | " + (answerNote ?? "")
    }
}
