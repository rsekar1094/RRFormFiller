//
//  AdvancedUsage.swift
//  RRFormFiller Examples
//
//  Created by Rajasekhar on 26/09/25.
//

import SwiftUI
import RRFormFiller
import Combine

// MARK: - Advanced Usage Example

/// This example demonstrates advanced features like error handling, state management, and retry logic
struct AdvancedUsageExample: View {
    @StateObject private var formFiller = RRFormFiller.createManager()
    @State private var showingErrorAlert = false
    @State private var currentError: FormFillerError?
    @State private var cancellables = Set<AnyCancellable>()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // State indicator
                StateIndicator(state: formFiller.stateManager.currentState)
                
                // Error display
                if let error = formFiller.lastError {
                    ErrorDisplay(error: error) {
                        formFiller.retry()
                    } onDismiss: {
                        formFiller.reset()
                    }
                }
                
                // Main content
                if formFiller.currentSession != nil {
                    FormContent(formFiller: formFiller)
                } else {
                    WelcomeScreen {
                        startAdvancedSession()
                    }
                }
                
                Spacer()
                
                // Control panel
                ControlPanel(formFiller: formFiller)
            }
            .padding()
            .navigationTitle("Advanced Form Filling")
            .onAppear {
                setupStateMonitoring()
                setupDelegate()
            }
            .alert("Error", isPresented: $showingErrorAlert) {
                if let error = currentError, error.isRecoverable {
                    Button("Retry") {
                        formFiller.retry()
                    }
                }
                Button("Reset") {
                    formFiller.reset()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                if let error = currentError {
                    Text(error.userFriendlyMessage)
                }
            }
        }
    }
    
    private func setupStateMonitoring() {
        // Monitor state changes
        formFiller.stateManager.$currentState
            .sink { state in
                print("🔄 State changed to: \(state)")
                
                if case .error(let error) = state {
                    currentError = error
                    showingErrorAlert = true
                }
            }
            .store(in: &cancellables)
    }
    
    private func setupDelegate() {
        formFiller.delegate = AdvancedUsageDelegate()
    }
    
    private func startAdvancedSession() {
        let questions = [
            Question(questionText: "What is your full name?", keyword: "Name"),
            Question(questionText: "What is your email address?", keyword: "Email"),
            Question(questionText: "What is your phone number?", keyword: "Phone"),
            Question(questionText: "What is your date of birth?", keyword: "DOB"),
            Question(questionText: "What is your occupation?", keyword: "Job"),
            Question(questionText: "What city do you live in?", keyword: "City"),
            Question(questionText: "What is your annual income?", keyword: "Income")
        ]
        
        formFiller.startSession(with: questions)
    }
}

// MARK: - State Indicator

struct StateIndicator: View {
    let state: FormFillerState
    
    var body: some View {
        HStack {
            Circle()
                .fill(stateColor)
                .frame(width: 12, height: 12)
            
            Text(state.description)
                .font(.headline)
                .foregroundColor(stateColor)
        }
        .padding()
        .background(stateColor.opacity(0.1))
        .cornerRadius(8)
    }
    
    private var stateColor: Color {
        switch state {
        case .idle:
            return .blue
        case .listening:
            return .red
        case .processing:
            return .orange
        case .error:
            return .red
        case .completed:
            return .green
        }
    }
}

// MARK: - Error Display

struct ErrorDisplay: View {
    let error: FormFillerError
    let onRetry: () -> Void
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.red)
                
                Text("Error")
                    .font(.headline)
                    .foregroundColor(.red)
                
                Spacer()
            }
            
            Text(error.userFriendlyMessage)
                .font(.body)
            
            if error.isRecoverable {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Suggested actions:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    ForEach(error.recoveryActions, id: \.self) { action in
                        Text("• \(action)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            HStack {
                if error.isRecoverable {
                    Button("Retry") {
                        onRetry()
                    }
                    .buttonStyle(.borderedProminent)
                }
                
                Button("Reset") {
                    onDismiss()
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
        .background(Color.red.opacity(0.1))
        .cornerRadius(12)
    }
}

// MARK: - Form Content

struct FormContent: View {
    @ObservedObject var formFiller: FormFillerManager
    
    var body: some View {
        VStack(spacing: 16) {
            // Progress
            if let session = formFiller.currentSession {
                VStack {
                    Text("Progress: \(Int(session.completionPercentage * 100))%")
                        .font(.headline)
                    
                    ProgressView(value: session.completionPercentage)
                        .progressViewStyle(LinearProgressViewStyle())
                }
            }
            
            // Unanswered questions
            if let session = formFiller.currentSession, !session.unansweredQuestions.isEmpty {
                VStack(alignment: .leading) {
                    Text("Remaining Questions (\(session.unansweredQuestions.count))")
                        .font(.headline)
                    
                    LazyVGrid(columns: [
                        GridItem(.adaptive(minimum: 100))
                    ], spacing: 8) {
                        ForEach(session.unansweredQuestions) { question in
                            Text(question.keyword)
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.orange.opacity(0.2))
                                .cornerRadius(6)
                        }
                    }
                }
            }
            
            // Recognized text
            if !formFiller.recognizedText.isEmpty {
                VStack(alignment: .leading) {
                    Text("Recognized Text:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(formFiller.recognizedText)
                        .font(.body)
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                }
            }
        }
    }
}

// MARK: - Welcome Screen

struct WelcomeScreen: View {
    let onStart: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "mic.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("Welcome to Advanced Form Filling")
                .font(.title)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Text("This example demonstrates advanced features like error handling, state management, and retry logic.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("Start Advanced Session") {
                onStart()
            }
            .buttonStyle(.borderedProminent)
            .font(.headline)
        }
        .padding()
    }
}

// MARK: - Control Panel

struct ControlPanel: View {
    @ObservedObject var formFiller: FormFillerManager
    
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                // Voice control
                Button(action: toggleListening) {
                    HStack {
                        Image(systemName: formFiller.isListening ? "mic.slash.fill" : "mic.fill")
                        Text(formFiller.isListening ? "Stop" : "Listen")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(formFiller.isListening ? Color.red : Color.blue)
                    .cornerRadius(12)
                }
                .disabled(formFiller.currentSession?.isComplete == true)
                
                // End session
                Button("End Session") {
                    formFiller.endSession()
                }
                .buttonStyle(.bordered)
                .disabled(formFiller.currentSession == nil)
            }
            
            HStack(spacing: 16) {
                // Reset
                Button("Reset") {
                    formFiller.reset()
                }
                .buttonStyle(.bordered)
                
                // New session
                Button("New Session") {
                    startNewSession()
                }
                .buttonStyle(.borderedProminent)
            }
        }
    }
    
    private func toggleListening() {
        if formFiller.isListening {
            formFiller.stopListening()
        } else {
            formFiller.startListening()
        }
    }
    
    private func startNewSession() {
        let questions = RRFormFiller.createSampleQuestions()
        formFiller.startSession(with: questions)
    }
}

// MARK: - Advanced Usage Delegate

class AdvancedUsageDelegate: FormFillerDelegate {
    func formFiller(_ formFiller: FormFillerManager, didAnswerQuestion question: Question) {
        print("✅ Advanced: Answered \(question.keyword) = \(question.answer ?? "")")
    }
    
    func formFiller(_ formFiller: FormFillerManager, didCompleteSession session: FormSession) {
        print("🎉 Advanced: Session completed with \(session.answeredQuestions.count) answers")
    }
    
    func formFillerDidStartListening(_ formFiller: FormFillerManager) {
        print("🎤 Advanced: Started listening")
    }
    
    func formFillerDidStopListening(_ formFiller: FormFillerManager) {
        print("🔇 Advanced: Stopped listening")
    }
    
    func formFiller(_ formFiller: FormFillerManager, didEncounterError error: FormFillerError) {
        print("❌ Advanced: Error - \(error.localizedDescription)")
    }
    
    func formFiller(_ formFiller: FormFillerManager, didRecognizeSpeech text: String) {
        print("🗣️ Advanced: Recognized - \(text)")
    }
}

// MARK: - Preview

#Preview {
    AdvancedUsageExample()
}
