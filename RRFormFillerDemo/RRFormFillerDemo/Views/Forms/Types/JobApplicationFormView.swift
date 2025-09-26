//
//  JobApplicationFormView.swift
//  RRFormFillerDemo
//
//  Created by Rajasekhar on 26/09/25.
//

import SwiftUI
import RRFormFiller

// MARK: - Job Application Form View (Professional Layout)

struct JobApplicationFormView: View {
    let form: CustomForm
    @ObservedObject var formFiller: FormFillerManager
    @State private var processingDotScale: [CGFloat] = [1.0, 1.0, 1.0]
    
    var body: some View {
        ZStack {
            // Professional blue gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.blue.opacity(0.05),
                    Color.indigo.opacity(0.1),
                    Color.blue.opacity(0.05)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Professional Header
                    VStack(spacing: 16) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.blue, Color.indigo]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(height: 120)
                                .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 5)
                            
                            HStack {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Image(systemName: "briefcase.fill")
                                            .font(.title2)
                                            .foregroundColor(.white)
                                        
                                        Text("Job Application")
                                            .font(.title2)
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                    }
                                    
                                    Text("Professional Career Opportunity")
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.9))
                                }
                                
                                Spacer()
                                
                                if let session = formFiller.currentSession {
                                    VStack {
                                        Text("\(Int(session.completionPercentage * 100))%")
                                            .font(.title3)
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)
                                        
                                        Text("Complete")
                                            .font(.caption)
                                            .foregroundColor(.white.opacity(0.8))
                                    }
                                }
                            }
                            .padding()
                        }
                        
                        // Progress Bar
                        if let session = formFiller.currentSession {
                            ProgressView(value: session.completionPercentage)
                                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                                .scaleEffect(y: 2)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Form Fields in Professional Cards
                    if let session = formFiller.currentSession, !session.questions.isEmpty {
                        VStack(spacing: 16) {
                            Text("Required Information")
                                .font(.headline)
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal)
                            
                            ForEach(session.questions) { question in
                                ProfessionalFormField(
                                    question: question,
                                    gradient: form.gradient
                                )
                            }
                        }
                    }
                    
                    
                    Spacer(minLength: 100)
                }
            }
            
            // Floating Action Button
            VStack {
                Spacer()
                
                Button(action: toggleSession) {
                    switch formFiller.currentState {
                    case .idle, .listening, .error, .completed:
                        HStack(spacing: 12) {
                            Image(systemName: !formFiller.isListening ? "mic.fill" : "stop.fill")
                                .font(.title2)
                            Text(!formFiller.isListening ? "Start Session" : "End Session")
                                .font(.headline)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: formFiller.currentSession == nil ? [Color.blue, Color.indigo] : [Color.red, Color.pink]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(25)
                        .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                        .transition(.asymmetric(
                            insertion: .scale.combined(with: .opacity),
                            removal: .scale.combined(with: .opacity)
                        ))
                        
                    case .processing:
                        HStack(spacing: 12) {
                            // Animated loading dots
                            HStack(spacing: 4) {
                                ForEach(0..<3) { index in
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 8, height: 8)
                                        .scaleEffect(processingDotScale[index])
                                        .animation(
                                            .easeInOut(duration: 0.6)
                                            .repeatForever()
                                            .delay(Double(index) * 0.2),
                                            value: processingDotScale[index]
                                        )
                                }
                            }
                            
                            Text("Processing...")
                                .font(.headline)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue, Color.indigo]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(25)
                        .shadow(color: .blue.opacity(0.3), radius: 8, x: 0, y: 4)
                        .transition(.asymmetric(
                            insertion: .scale.combined(with: .opacity),
                            removal: .scale.combined(with: .opacity)
                        ))
                    }
                }
                .disabled(formFiller.currentState == .processing)
                .animation(.easeInOut(duration: 0.3), value: formFiller.currentState)
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
        }
        .onChange(of: formFiller.currentState) { newState in
            if newState == .processing {
                startProcessingAnimation()
            } else {
                stopProcessingAnimation()
            }
        }
    }
    
    private func toggleSession() {
        if formFiller.isListening {
            formFiller.endSession()
        } else {
            formFiller.startListening()
        }
    }
    
    private func startProcessingAnimation() {
        withAnimation(.easeInOut(duration: 0.6).repeatForever()) {
            processingDotScale = [1.5, 1.0, 1.0]
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.easeInOut(duration: 0.6).repeatForever()) {
                processingDotScale = [1.0, 1.5, 1.0]
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.easeInOut(duration: 0.6).repeatForever()) {
                processingDotScale = [1.0, 1.0, 1.5]
            }
        }
    }
    
    private func stopProcessingAnimation() {
        withAnimation(.easeInOut(duration: 0.3)) {
            processingDotScale = [1.0, 1.0, 1.0]
        }
    }
}

struct ProfessionalFormField: View {
    let question: Question
    let gradient: [Color]
    
    var body: some View {
        HStack(spacing: 16) {
            // Field Icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: question.isAnswered ? [Color.green, Color.mint] : gradient),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 40, height: 40)
                
                Image(systemName: question.isAnswered ? "checkmark.circle.fill" : iconForKeyword(question.keyword))
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
            }
            
            // Field Content
            VStack(alignment: .leading, spacing: 4) {
                Text(question.keyword)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                if question.isAnswered, let answer = question.answer {
                    Text(answer)
                        .font(.subheadline)
                        .foregroundColor(.green)
                        .fontWeight(.medium)
                } else {
                    Text(question.questionText)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }
            
            Spacer()
            
            // Status Indicator
            if question.isAnswered {
                Circle()
                    .fill(Color.green)
                    .frame(width: 12, height: 12)
            } else {
                Circle()
                    .fill(Color.orange)
                    .frame(width: 12, height: 12)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(question.isAnswered ? Color.green.opacity(0.3) : Color.clear, lineWidth: 2)
                )
                .shadow(color: question.isAnswered ? .green.opacity(0.1) : .black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
        .padding(.horizontal)
    }
    
    private func iconForKeyword(_ keyword: String) -> String {
        switch keyword.lowercased() {
        case "name": return "person.fill"
        case "email": return "envelope.fill"
        case "phone": return "phone.fill"
        case "jobtitle", "title": return "briefcase.fill"
        case "experience": return "clock.fill"
        default: return "doc.text.fill"
        }
    }
}

#Preview {
    let sampleForm = CustomForm(
        name: "Job Application",
        questions: [
            Question(questionText: "What is your full name?", keyword: "Name"),
            Question(questionText: "What is your email address?", keyword: "Email")
        ],
        gradient: [Color.blue, Color.cyan]
    )
    
    JobApplicationFormView(
        form: sampleForm,
        formFiller: RRFormFiller.createManager()
    )
}
