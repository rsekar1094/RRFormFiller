//
//  EventRegistrationFormView.swift
//  RRFormFillerDemo
//
//  Created by Rajasekhar on 26/09/25.
//

import SwiftUI
import RRFormFiller

// MARK: - Event Registration Form View (Modern Event Layout)

struct EventRegistrationFormView: View {
    let form: CustomForm
    @ObservedObject var formFiller: FormFillerManager
    @State private var processingDotScale: [CGFloat] = [1.0, 1.0, 1.0]
    
    var body: some View {
        ZStack {
            // Event orange gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.orange.opacity(0.05),
                    Color.yellow.opacity(0.1),
                    Color.orange.opacity(0.05)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Event Header
                    VStack(spacing: 16) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 24)
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.orange, Color.yellow]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(height: 140)
                                .shadow(color: .orange.opacity(0.3), radius: 10, x: 0, y: 5)
                            
                            VStack(spacing: 12) {
                                HStack {
                                    Image(systemName: "party.popper.fill")
                                        .font(.title)
                                        .foregroundColor(.white)
                                    
                                    Text("Event Registration")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                    
                                    Spacer()
                                }
                                
                                HStack {
                                    Text("Join the excitement!")
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.9))
                                    
                                    Spacer()
                                    
                                    if let session = formFiller.currentSession {
                                        VStack {
                                            Text("\(Int(session.completionPercentage * 100))%")
                                                .font(.title3)
                                                .fontWeight(.bold)
                                                .foregroundColor(.white)
                                            
                                            Text("Done")
                                                .font(.caption)
                                                .foregroundColor(.white.opacity(0.8))
                                        }
                                    }
                                }
                            }
                            .padding()
                        }
                        
                        // Progress Bar
                        if let session = formFiller.currentSession {
                            ProgressView(value: session.completionPercentage)
                                .progressViewStyle(LinearProgressViewStyle(tint: .orange))
                                .scaleEffect(y: 2)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Event Form Fields
                    if let session = formFiller.currentSession, !session.questions.isEmpty {
                        VStack(spacing: 16) {
                            Text("Registration Details")
                                .font(.headline)
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal)
                            
                            ForEach(session.questions) { question in
                                EventFormField(question: question)
                            }
                        }
                    }
                    
                    
                    Spacer(minLength: 100)
                }
            }
            
            // Event Action Buttons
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
                                gradient: Gradient(colors: formFiller.currentSession == nil ? [Color.orange, Color.yellow] : [Color.red, Color.pink]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(25)
                        .shadow(color: .orange.opacity(0.3), radius: 8, x: 0, y: 4)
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
                                gradient: Gradient(colors: [Color.orange, Color.yellow]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(25)
                        .shadow(color: .orange.opacity(0.3), radius: 8, x: 0, y: 4)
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

struct EventFormField: View {
    let question: Question
    
    var body: some View {
        HStack(spacing: 16) {
            // Field Icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: question.isAnswered ? [Color.green, Color.mint] : [Color.orange, Color.yellow]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)
                
                Image(systemName: question.isAnswered ? "checkmark.circle.fill" : iconForKeyword(question.keyword))
                    .font(.system(size: 20, weight: .medium))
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
            
            // Status indicator
            if question.isAnswered {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.green)
            } else {
                Image(systemName: "arrow.right.circle.fill")
                    .font(.title2)
                    .foregroundColor(.orange)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(question.isAnswered ? Color.green.opacity(0.3) : Color.orange.opacity(0.1), lineWidth: 2)
                )
                .shadow(color: question.isAnswered ? .green.opacity(0.1) : .orange.opacity(0.1), radius: 8, x: 0, y: 2)
        )
        .padding(.horizontal)
    }
    
    private func iconForKeyword(_ keyword: String) -> String {
        switch keyword.lowercased() {
        case "name": return "person.fill"
        case "email": return "envelope.fill"
        case "phone": return "phone.fill"
        case "guests": return "person.2.fill"
        case "dietary": return "fork.knife"
        default: return "star.fill"
        }
    }
}

#Preview {
    let sampleForm = CustomForm(
        name: "Event Registration",
        questions: [
            Question(questionText: "What is your full name?", keyword: "Name"),
            Question(questionText: "What is your email address?", keyword: "Email")
        ],
        gradient: [Color.orange, Color.yellow]
    )
    
    EventRegistrationFormView(
        form: sampleForm,
        formFiller: RRFormFiller.createManager()
    )
}
