//
//  BasicUsage.swift
//  RRFormFiller Examples
//
//  Created by Rajasekhar on 26/09/25.
//

import SwiftUI
import RRFormFiller

// MARK: - Basic Usage Example

/// This example demonstrates the basic usage of RRFormFiller
struct BasicUsageExample: View {
    @StateObject private var formFiller = RRFormFiller.createManager()
    @State private var showingAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Basic Form Filling Example")
                .font(.title)
                .fontWeight(.bold)
            
            // Progress indicator
            if let session = formFiller.currentSession {
                VStack {
                    Text("Progress: \(Int(session.completionPercentage * 100))%")
                        .font(.headline)
                    
                    ProgressView(value: session.completionPercentage)
                        .progressViewStyle(LinearProgressViewStyle())
                }
                .padding()
            }
            
            // Unanswered questions
            if let session = formFiller.currentSession, !session.unansweredQuestions.isEmpty {
                VStack(alignment: .leading) {
                    Text("Remaining Questions:")
                        .font(.headline)
                    
                    ForEach(session.unansweredQuestions) { question in
                        HStack {
                            Text(question.keyword)
                                .font(.subheadline)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.orange.opacity(0.2))
                                .cornerRadius(8)
                            
                            Spacer()
                        }
                    }
                }
                .padding()
            }
            
            // Voice control
            Button(action: toggleListening) {
                HStack {
                    Image(systemName: formFiller.isListening ? "mic.slash.fill" : "mic.fill")
                    Text(formFiller.isListening ? "Stop Listening" : "Start Listening")
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding()
                .background(formFiller.isListening ? Color.red : Color.blue)
                .cornerRadius(12)
            }
            .disabled(formFiller.currentSession?.isComplete == true)
            
            // Recognized text
            if !formFiller.recognizedText.isEmpty {
                VStack {
                    Text("Recognized:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(formFiller.recognizedText)
                        .font(.body)
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }
            }
            
            Spacer()
            
            // Action buttons
            HStack {
                Button("Start New Session") {
                    startNewSession()
                }
                .buttonStyle(.bordered)
                
                Button("End Session") {
                    endSession()
                }
                .buttonStyle(.borderedProminent)
                .disabled(formFiller.currentSession == nil)
            }
        }
        .padding()
        .onAppear {
            setupDelegate()
            startNewSession()
        }
        .alert("Message", isPresented: $showingAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func setupDelegate() {
        formFiller.delegate = BasicUsageDelegate { message in
            alertMessage = message
            showingAlert = true
        }
    }
    
    private func startNewSession() {
        let questions = [
            Question(questionText: "What is your full name?", keyword: "Name"),
            Question(questionText: "How old are you?", keyword: "Age"),
            Question(questionText: "What city do you live in?", keyword: "City"),
            Question(questionText: "What is your occupation?", keyword: "Job")
        ]
        
        formFiller.startSession(with: questions)
    }
    
    private func toggleListening() {
        if formFiller.isListening {
            formFiller.stopListening()
        } else {
            formFiller.startListening()
        }
    }
    
    private func endSession() {
        formFiller.endSession()
    }
}

// MARK: - Basic Usage Delegate

class BasicUsageDelegate: FormFillerDelegate {
    private let onMessage: (String) -> Void
    
    init(onMessage: @escaping (String) -> Void) {
        self.onMessage = onMessage
    }
    
    func formFiller(_ formFiller: FormFillerManager, didAnswerQuestion question: Question) {
        onMessage("✅ Answered: \(question.keyword) = \(question.answer ?? "")")
    }
    
    func formFiller(_ formFiller: FormFillerManager, didCompleteSession session: FormSession) {
        onMessage("🎉 Session completed with \(session.answeredQuestions.count) answers!")
    }
    
    func formFillerDidStartListening(_ formFiller: FormFillerManager) {
        onMessage("🎤 Started listening...")
    }
    
    func formFillerDidStopListening(_ formFiller: FormFillerManager) {
        onMessage("🔇 Stopped listening")
    }
    
    func formFiller(_ formFiller: FormFillerManager, didEncounterError error: FormFillerError) {
        onMessage("❌ Error: \(error.userFriendlyMessage)")
    }
    
    func formFiller(_ formFiller: FormFillerManager, didRecognizeSpeech text: String) {
        onMessage("🗣️ Recognized: \(text)")
    }
}

// MARK: - Preview

#Preview {
    BasicUsageExample()
}
