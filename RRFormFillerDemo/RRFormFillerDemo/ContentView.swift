//
//  ContentView.swift
//  RRFormFillerDemo
//
//  Created by Rajasekhar on 26/09/25.
//

import SwiftUI
import RRFormFiller

struct ContentView: View {
    @StateObject private var formFiller = RRFormFiller.createManager()
    @State private var showingSummary = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 8) {
                    Text("Smart Form Filling")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    if let session = formFiller.currentSession {
                        Text("\(Int(session.completionPercentage * 100))% Complete")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        ProgressView(value: session.completionPercentage)
                            .progressViewStyle(LinearProgressViewStyle())
                    }
                }
                .padding()
                
                // Unanswered Keywords Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Unanswered Questions")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    if let session = formFiller.currentSession, !session.unansweredQuestions.isEmpty {
                        LazyVGrid(columns: [
                            GridItem(.adaptive(minimum: 100))
                        ], spacing: 12) {
                            ForEach(session.unansweredQuestions) { question in
                                KeywordChip(keyword: question.keyword)
                            }
                        }
                        .padding(.horizontal)
                    } else {
                        Text("All questions answered! 🎉")
                            .font(.headline)
                            .foregroundColor(.green)
                            .padding()
                    }
                }
                
                Spacer()
                
                // Voice Recognition Status
                if formFiller.isListening {
                    VStack(spacing: 8) {
                        Image(systemName: "mic.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.red)
                            .scaleEffect(1.2)
                            .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: formFiller.isListening)
                        
                        Text("Listening...")
                            .font(.headline)
                            .foregroundColor(.red)
                        
                        if !formFiller.recognizedText.isEmpty {
                            Text("\"\(formFiller.recognizedText)\"")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                    }
                    .padding()
                }
                
                // Control Buttons
                VStack(spacing: 16) {
                    HStack(spacing: 20) {
                        // Start/Stop Listening Button
                        Button(action: {
                            if formFiller.isListening {
                                formFiller.stopListening()
                            } else {
                                formFiller.startListening()
                            }
                        }) {
                            HStack {
                                Image(systemName: formFiller.isListening ? "mic.slash.fill" : "mic.fill")
                                Text(formFiller.isListening ? "Stop" : "Start Listening")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .background(formFiller.isListening ? Color.red : Color.blue)
                            .cornerRadius(12)
                        }
                        .disabled(formFiller.currentSession?.isComplete == true)
                        
                        // End Session Button
                        Button(action: {
                            formFiller.endSession()
                            showingSummary = true
                        }) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                Text("End Session")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.green)
                            .cornerRadius(12)
                        }
                    }
                    
                    // Start New Session Button
                    if formFiller.currentSession == nil {
                        Button(action: {
                            let questions = RRFormFiller.createSampleQuestions()
                            formFiller.startSession(with: questions)
                        }) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                Text("Start New Session")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.blue)
                            .cornerRadius(12)
                        }
                    }
                }
                .padding()
            }
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showingSummary) {
            SummaryView(session: formFiller.currentSession)
        }
        .onAppear {
            // Set up delegate
            formFiller.delegate = FormFillerDelegateImpl()
        }
    }
}

// MARK: - Keyword Chip View

struct KeywordChip: View {
    let keyword: String
    
    var body: some View {
        Text(keyword)
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundColor(.primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.blue.opacity(0.1))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.blue, lineWidth: 1)
            )
            .cornerRadius(20)
    }
}

// MARK: - Form Filler Delegate Implementation

class FormFillerDelegateImpl: FormFillerDelegate {
    func formFiller(_ formFiller: FormFillerManager, didAnswerQuestion question: Question) {
        print("✅ Answered question: \(question.keyword) - \(question.answer ?? "")")
    }
    
    func formFiller(_ formFiller: FormFillerManager, didCompleteSession session: FormSession) {
        print("🎉 Session completed with \(session.answeredQuestions.count) answers")
    }
    
    func formFillerDidStartListening(_ formFiller: FormFillerManager) {
        print("🎤 Started listening...")
    }
    
    func formFillerDidStopListening(_ formFiller: FormFillerManager) {
        print("🔇 Stopped listening")
    }
    
    func formFiller(_ formFiller: FormFillerManager, didEncounterError error: FormFillerError) {
        print("❌ Error: \(error.localizedDescription)")
    }
    
    func formFiller(_ formFiller: FormFillerManager, didRecognizeSpeech text: String) {
        print("🗣️ Recognized: \(text)")
    }
}

#Preview {
    ContentView()
}
