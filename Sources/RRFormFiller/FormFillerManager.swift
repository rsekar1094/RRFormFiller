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
@available(iOS 15.0, *)
@MainActor
public class FormFillerManager: ObservableObject {
    
    // MARK: - Published Properties
    @Published public private(set) var currentSession: FormSession?
    @Published public private(set) var isListening = false
    @Published public private(set) var recognizedText = ""
    @Published public private(set) var lastError: FormFillerError?
    @Published public private(set) var stateManager = FormFillerStateManager()
    
    // MARK: - Private Properties
    public weak var delegate: FormFillerDelegate?
    private let speechService: SpeechRecognitionService
    private let llmService: LLMService
    private let errorRecoveryManager = ErrorRecoveryManager()
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    public init(delegate: FormFillerDelegate? = nil) {
        self.delegate = delegate
        self.speechService = SpeechRecognitionService()
        self.llmService = LLMService()
        
        setupSpeechServiceCallbacks()
        setupStateManager()
    }
    
    // MARK: - Public Methods
    
    /// Starts a new form session with the given questions
    public func startSession(with questions: [Question]) {
        stateManager.transition(to: .idle)
        currentSession = FormSession(questions: questions)
        lastError = nil
    }
    
    /// Ends the current session
    public func endSession() {
        guard var session = currentSession else { return }
        session.completedAt = Date()
        currentSession = session
        stateManager.transition(to: .completed)
        delegate?.formFiller(self, didCompleteSession: session)
    }
    
    /// Starts listening for voice input
    public func startListening() {
        guard let session = currentSession, !session.isComplete else {
            let error = FormFillerError.sessionNotFound
            lastError = error
            stateManager.transition(to: .error(error))
            delegate?.formFiller(self, didEncounterError: error)
            return
        }
        
        stateManager.transition(to: .listening)
        speechService.startListening()
    }
    
    /// Stops listening for voice input
    public func stopListening() {
        stateManager.transition(to: .idle)
        speechService.stopListening()
    }
    
    /// Manually answers a question (for testing or manual input)
    public func answerQuestion(_ questionId: UUID, with answer: String) {
        guard var session = currentSession else { return }
        
        if let index = session.questions.firstIndex(where: { $0.id == questionId }) {
            var updatedQuestions = session.questions
            updatedQuestions[index].answer = answer
            currentSession = FormSession(
                id: session.id,
                questions: updatedQuestions,
                createdAt: session.createdAt,
                completedAt: session.completedAt
            )
            
            delegate?.formFiller(self, didAnswerQuestion: updatedQuestions[index])
        }
    }
    
    /// Retries the last failed operation
    public func retry() {
        guard let error = lastError else { return }
        
        Task { @MainActor in
            let result = await errorRecoveryManager.attemptRecovery(from: error) { @MainActor in
                // Retry the appropriate operation based on the error
                switch error {
                case .speechRecognitionNotAvailable, .speechRecognitionDenied, .audioSessionError:
                    throw error
                case .llmProcessingError, .questionMappingFailed:
                    // Retry processing the last recognized text
                    if !recognizedText.isEmpty {
                        try await processRecognizedText(recognizedText)
                    }
                case .sessionNotFound:
                    // Cannot retry without a session
                    throw error
                }
            }
            
            switch result {
            case .success:
                stateManager.transition(to: .idle)
            case .failure(let retryError):
                stateManager.transition(to: .error(retryError))
                lastError = retryError
                delegate?.formFiller(self, didEncounterError: retryError)
            }
        }
    }
    
    /// Resets the form filler to initial state
    public func reset() {
        currentSession = nil
        lastError = nil
        recognizedText = ""
        isListening = false
        stateManager.transition(to: .idle)
        errorRecoveryManager.resetAllRetryCounts()
    }
    
    // MARK: - Private Methods
    
    private func setupSpeechServiceCallbacks() {
        speechService.onTextRecognized = { [weak self] text in
            guard let self = self else { return }
            self.recognizedText = text
            self.delegate?.formFiller(self, didRecognizeSpeech: text)
        }
        
        speechService.onError = { [weak self] error in
            guard let self = self else { return }
            self.lastError = error
            self.delegate?.formFiller(self, didEncounterError: error)
        }
        
        speechService.onListeningStateChanged = { [weak self] isListening in
            guard let self = self else { return }
            self.isListening = isListening
            
            if isListening {
                self.delegate?.formFillerDidStartListening(self)
            } else {
                self.delegate?.formFillerDidStopListening(self)
            }
        }
    }
    
    private func setupStateManager() {
        // Observe state changes and update UI accordingly
        stateManager.$currentState
            .sink { [weak self] state in
                self?.handleStateChange(state)
            }
            .store(in: &cancellables)
    }
    
    private func handleStateChange(_ state: FormFillerState) {
        switch state {
        case .listening:
            isListening = true
        case .processing:
            isListening = false
        case .error(let error):
            isListening = false
            lastError = error
        case .idle, .completed:
            isListening = false
        }
    }
    
    private func processRecognizedText(_ text: String) {
        guard let session = currentSession else { return }
        
        stateManager.transition(to: .processing)
        
        Task { @MainActor in
            do {
                let mappedQuestion = try await llmService.mapResponseToQuestion(text, questions: session.unansweredQuestions)
                
                answerQuestion(mappedQuestion.id, with: text)
                stateManager.transition(to: .idle)
            } catch {
                let error = FormFillerError.llmProcessingError(error.localizedDescription)
                lastError = error
                stateManager.transition(to: .error(error))
                delegate?.formFiller(self, didEncounterError: error)
            }
        }
    }
}
