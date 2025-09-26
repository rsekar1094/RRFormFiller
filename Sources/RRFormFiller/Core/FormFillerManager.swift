//
//  FormFillerManager.swift
//  RRFormFiller
//
//  Created by Rajasekhar on 26/09/25.
//

import Foundation
import Combine

// MARK: - Form Filler Manager

/// Main coordinator class for the RRFormFiller package

@MainActor
public class FormFillerManager: ObservableObject {
    
    // MARK: - Published Properties
    @Published public private(set) var currentSession: FormSession?
    @Published public private(set) var recognizedText = ""
    @Published public private(set) var lastError: FormFillerError?
    @Published public private(set) var currentState: FormFillerState = .idle
    
    // MARK: - Private Properties
    private let speechService: SpeechRecognitionService
    private var llmService: LLMService!
    private var cancellables = Set<AnyCancellable>()
    private var extractAgainOnCompletion: Bool = false
    
    // MARK: - Initialization
    public init() {
        self.speechService = SpeechRecognitionService()
        if #available(iOS 26.0, *) {
            llmService = InBuiltLLMService()
        }
        setupSpeechServiceCallbacks()
    }
    
    // MARK: - Public Methods
    
    /// Starts a new form session with the given questions
    public func startSession(with questions: [Question]) {
        currentState = .idle
        currentSession = FormSession(questions: questions)
        lastError = nil
    }
    
    /// Ends the current session
    public func endSession() {
        Task {
            currentState = .processing
            self.speechService.stopListening()
            
            await extractFinalAnswers(for: recognizedText)
            
            if var session = currentSession {
                session.completedAt = Date()
                currentSession = session
            }
            
            currentState = .completed
        }
    }
    
    /// Starts listening for voice input
    public func startListening() {
        guard let session = currentSession, !session.isComplete else {
            let error = FormFillerError.sessionNotFound
            lastError = error
            currentState = .error(error)
            return
        }
        
        currentState = .listening
        speechService.startListening()
    }
    
    /// Stops listening for voice input
    public func stopListening() {
        currentState = .idle
        speechService.stopListening()
    }
    
    /// Manually answers a question (for testing or manual input)
    public func mapAnswers(answerData: [String: String?]) {
        guard var session = currentSession else { return }
        
        var updatedQuestions = session.questions
        var answeredQuestions: [Question] = []
        for index in 0 ..< updatedQuestions.count {
            let currentQuestion = updatedQuestions[index]
            if let answer = answerData[currentQuestion.id.uuidString] {
                updatedQuestions[index].answer = answer
                answeredQuestions.append(currentQuestion)
            } else {
                updatedQuestions[index].answer = nil
            }
        }
        
        currentSession = FormSession(
            id: session.id,
            questions: updatedQuestions,
            createdAt: session.createdAt,
            completedAt: session.completedAt
        )
    }
    
    /// Resets the form filler to initial state
    public func reset() {
        currentSession = nil
        lastError = nil
        recognizedText = ""
        currentState = .idle
    }
}

private extension FormFillerManager {
    func setupSpeechServiceCallbacks() {
        speechService.onTextRecognized = { [weak self] text in
            guard let self = self else { return }
            guard currentState == .listening else { return }
            
            self.recognizedText = text
            Task {
                await self.extractAnswers(for: text, isFinalText: false)
            }
        }
        
        speechService.onError = { [weak self] error in
            guard let self = self else { return }
            self.lastError = error
        }
    }
    
    func extractAnswers(for text: String, isFinalText: Bool) async {
        guard let session = currentSession else { return }
        guard isFinalText || text.count > 20 else { return }
        
        do {
            let response: LLMResponse
            if isFinalText {
                response = try await llmService.processFinalInput(for: text, with: session.questions)
            } else {
                response = try await llmService.processStreamingInput(for: text, with: session.questions)
            }
            
            await MainActor.run {
                mapAnswers(answerData: response.extractedAnswers)
                
                if currentState == .listening && extractAgainOnCompletion {
                    extractAgainOnCompletion = false
                    Task { await extractAnswers(for: self.recognizedText, isFinalText: false) }
                }
            }
            
        } catch let error {
            if let error = error as? LLMError {
                switch error {
                case .alreadyResponding:
                    extractAgainOnCompletion = true
                }
            } else {
                let error = FormFillerError.llmProcessingError(error.localizedDescription)
                lastError = error
            }
        }
    }
    
    func extractFinalAnswers(for text: String) async {
        await llmService.awaitProcessingCompletion()
        await extractAnswers(for: text, isFinalText: true)
    }
}

public extension FormFillerManager {
    var isListening: Bool { currentState == .listening }
}
