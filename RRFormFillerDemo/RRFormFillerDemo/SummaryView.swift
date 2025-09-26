//
//  SummaryView.swift
//  RRFormFillerDemo
//
//  Created by Rajasekhar on 26/09/25.
//

import SwiftUI
import RRFormFiller

struct SummaryView: View {
    let session: FormSession?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.green)
                    
                    Text("Session Complete!")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    if let session = session {
                        Text("Answered \(session.answeredQuestions.count) of \(session.questions.count) questions")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                
                // Answers List
                if let session = session, !session.answeredQuestions.isEmpty {
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            ForEach(session.answeredQuestions) { question in
                                AnswerRow(question: question)
                            }
                        }
                        .padding(.horizontal)
                    }
                } else {
                    VStack(spacing: 16) {
                        Image(systemName: "questionmark.circle")
                            .font(.system(size: 40))
                            .foregroundColor(.secondary)
                        
                        Text("No answers recorded")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                }
                
                Spacer()
                
                // Action Buttons
                VStack(spacing: 12) {
                    Button(action: {
                        dismiss()
                    }) {
                        HStack {
                            Image(systemName: "arrow.left.circle.fill")
                            Text("Back to Form")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.blue)
                        .cornerRadius(12)
                    }
                    
                    if let session = session, !session.answeredQuestions.isEmpty {
                        Button(action: {
                            shareAnswers()
                        }) {
                            HStack {
                                Image(systemName: "square.and.arrow.up")
                                Text("Share Answers")
                            }
                            .font(.headline)
                            .foregroundColor(.blue)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(12)
                        }
                    }
                }
                .padding()
            }
            .navigationBarHidden(true)
        }
    }
    
    private func shareAnswers() {
        guard let session = session else { return }
        
        var shareText = "Form Answers Summary\n\n"
        
        for question in session.answeredQuestions {
            shareText += "Q: \(question.questionText)\n"
            shareText += "A: \(question.answer ?? "")\n\n"
        }
        
        let activityViewController = UIActivityViewController(
            activityItems: [shareText],
            applicationActivities: nil
        )
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController?.present(activityViewController, animated: true)
        }
    }
}

// MARK: - Answer Row View

struct AnswerRow: View {
    let question: Question
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(question.keyword)
                    .font(.headline)
                    .foregroundColor(.blue)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
                
                Spacer()
            }
            
            Text(question.questionText)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Text(question.answer ?? "")
                .font(.body)
                .foregroundColor(.primary)
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .gray.opacity(0.2), radius: 2, x: 0, y: 1)
    }
}

#Preview {
    SummaryView(session: FormSession(questions: [
        Question(questionText: "What is your full name?", keyword: "Name", answer: "John Doe"),
        Question(questionText: "How old are you?", keyword: "Age", answer: "30"),
        Question(questionText: "What city do you live in?", keyword: "City", answer: "New York")
    ]))
}
