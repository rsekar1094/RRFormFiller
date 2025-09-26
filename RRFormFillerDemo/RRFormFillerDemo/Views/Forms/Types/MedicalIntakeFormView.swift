//
//  MedicalIntakeFormView.swift
//  RRFormFillerDemo
//
//  Created by Rajasekhar on 26/09/25.
//

import SwiftUI
import RRFormFiller

// MARK: - Medical Intake Form View (Healthcare Layout)

struct MedicalIntakeFormView: View {
    let form: CustomForm
    @ObservedObject var formFiller: FormFillerManager
    @State private var processingDotScale: [CGFloat] = [1.0, 1.0, 1.0]
    
    var body: some View {
        ZStack {
            // Medical green gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.green.opacity(0.05),
                    Color.mint.opacity(0.1),
                    Color.green.opacity(0.05)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    // Medical Header
                    VStack(spacing: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Image(systemName: "cross.case.fill")
                                        .font(.title2)
                                        .foregroundColor(.green)
                                    
                                    Text("Medical Intake")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(.primary)
                                }
                                
                                Text("Patient Information Form")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            if let session = formFiller.currentSession {
                                VStack {
                                    Text("\(Int(session.completionPercentage * 100))%")
                                        .font(.title3)
                                        .fontWeight(.bold)
                                        .foregroundColor(.green)
                                    
                                    Text("Complete")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.systemBackground))
                                .shadow(color: .green.opacity(0.1), radius: 8, x: 0, y: 2)
                        )
                        
                        // Progress Bar
                        if let session = formFiller.currentSession {
                            ProgressView(value: session.completionPercentage)
                                .progressViewStyle(LinearProgressViewStyle(tint: .green))
                                .scaleEffect(y: 2)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Medical Form Fields
                    if let session = formFiller.currentSession, !session.questions.isEmpty {
                        VStack(spacing: 12) {
                            ForEach(session.questions) { question in
                                MedicalFormField(question: question)
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    
                    Spacer(minLength: 100)
                }
            }
            
            // Medical Action Buttons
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
                                gradient: Gradient(colors: formFiller.currentSession == nil ? [Color.green, Color.mint] : [Color.red, Color.pink]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(25)
                        .shadow(color: .green.opacity(0.3), radius: 8, x: 0, y: 4)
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
                                gradient: Gradient(colors: [Color.green, Color.mint]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(25)
                        .shadow(color: .green.opacity(0.3), radius: 8, x: 0, y: 4)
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

struct MedicalFormField: View {
    let question: Question
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: question.isAnswered ? "checkmark.circle.fill" : iconForKeyword(question.keyword))
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(question.isAnswered ? .green : .green)
                    .frame(width: 20)
                
                Text(question.keyword)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                if question.isAnswered {
                    Text("Completed")
                        .font(.caption)
                        .foregroundColor(.green)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.green.opacity(0.1))
                        .cornerRadius(4)
                } else {
                    Text("Required")
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(4)
                }
            }
            
            if question.isAnswered, let answer = question.answer {
                Text(answer)
                    .font(.subheadline)
                    .foregroundColor(.green)
                    .fontWeight(.medium)
                    .padding(.leading, 28)
            } else {
                Text(question.questionText)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.leading, 28)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(question.isAnswered ? Color.green.opacity(0.4) : Color.green.opacity(0.2), lineWidth: question.isAnswered ? 2 : 1)
                )
                .shadow(color: question.isAnswered ? .green.opacity(0.15) : .green.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
    
    private func iconForKeyword(_ keyword: String) -> String {
        switch keyword.lowercased() {
        case "name": return "person.fill"
        case "dob", "birth": return "calendar"
        case "phone": return "phone.fill"
        case "allergies": return "exclamationmark.triangle.fill"
        case "medications": return "pills.fill"
        default: return "cross.case.fill"
        }
    }
}

#Preview {
    let sampleForm = CustomForm(
        name: "Medical Intake",
        questions: [
            Question(questionText: "What is your full name?", keyword: "Name"),
            Question(questionText: "What is your date of birth?", keyword: "DOB")
        ],
        gradient: [Color.green, Color.mint]
    )
    
    MedicalIntakeFormView(
        form: sampleForm,
        formFiller: RRFormFiller.createManager()
    )
}
