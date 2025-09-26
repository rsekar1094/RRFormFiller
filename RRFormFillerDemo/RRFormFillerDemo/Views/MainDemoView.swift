//
//  ContentView.swift
//  RRFormFillerDemo
//
//  Created by Rajasekhar on 26/09/25.
//

import SwiftUI
import RRFormFiller

struct MainDemoView: View {
    @StateObject private var formFiller = RRFormFiller.createManager()
    @State private var showingSummary = false
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.blue.opacity(0.1),
                    Color.purple.opacity(0.1),
                    Color.pink.opacity(0.1)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.blue, Color.purple]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 80, height: 80)
                            .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 5)
                        
                        Image(systemName: "mic.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                    }
                    
                    VStack(spacing: 8) {
                        Text("Smart Form Filling")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.blue, Color.purple]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        
                        if let session = formFiller.currentSession {
                            Text("\(Int(session.completionPercentage * 100))% Complete")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            ProgressView(value: session.completionPercentage)
                                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                                .scaleEffect(y: 2)
                        }
                    }
                }
                .padding(.top, 20)
                
                // Unanswered Questions
                if let session = formFiller.currentSession, !session.unansweredQuestions.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Remaining Questions")
                            .font(.headline)
                            .foregroundColor(.primary)
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: [
                            GridItem(.adaptive(minimum: 100))
                        ], spacing: 12) {
                            ForEach(session.unansweredQuestions) { question in
                                KeywordChip(keyword: question.keyword)
                            }
                        }
                        .padding(.horizontal)
                    }
                } else if formFiller.currentSession?.isComplete == true {
                    VStack(spacing: 16) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.green)
                        
                        Text("All questions answered! 🎉")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.green)
                    }
                    .padding()
                }
                
                Spacer()
                
                // Voice Control
                VStack(spacing: 16) {
                    if formFiller.isListening {
                        VStack(spacing: 12) {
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
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.gray.opacity(0.1))
                                    )
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.systemBackground))
                                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
                        )
                    }
                    
                    HStack(spacing: 16) {
                        Button(action: toggleListening) {
                            HStack {
                                Image(systemName: formFiller.isListening ? "mic.slash.fill" : "mic.fill")
                                Text(formFiller.isListening ? "Stop" : "Start Listening")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: formFiller.isListening ? [Color.red, Color.pink] : [Color.blue, Color.purple]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(25)
                            .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .disabled(formFiller.currentSession?.isComplete == true)
                        
                        if formFiller.currentSession != nil {
                            Button("End Session") {
                                formFiller.endSession()
                                showingSummary = true
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.green, Color.mint]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(25)
                            .shadow(color: .green.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                    }
                    
                    if formFiller.currentSession == nil {
                        Button("Start New Session") {
                            let questions = RRFormFiller.createSampleQuestions()
                            formFiller.startSession(with: questions)
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.orange, Color.yellow]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(25)
                        .shadow(color: .orange.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 40)
            }
        }
        .navigationTitle("Main Demo")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingSummary) {
            SummaryView(session: formFiller.currentSession)
        }
    }
    
    private func toggleListening() {
        if formFiller.isListening {
            formFiller.stopListening()
        } else {
            formFiller.startListening()
        }
    }
}

struct KeywordChip: View {
    let keyword: String
    
    var body: some View {
        Text(keyword)
            .font(.subheadline)
            .fontWeight(.medium)
            .foregroundColor(.primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.2), Color.purple.opacity(0.2)]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.blue, Color.purple]),
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 1
                    )
            )
            .cornerRadius(20)
    }
}

#Preview {
    NavigationView {
        MainDemoView()
    }
}
