//
//  FormCard.swift
//  RRFormFillerDemo
//
//  Created by Rajasekhar on 26/09/25.
//

import SwiftUI
import RRFormFiller

struct FormCard: View {
    let form: CustomForm
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Icon with gradient background
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: form.gradient),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 50, height: 50)
                        .shadow(color: form.gradient.first?.opacity(0.3) ?? .clear, radius: 8, x: 0, y: 4)
                    
                    Image(systemName: iconForForm(form.name))
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                // Content
                VStack(alignment: .leading, spacing: 4) {
                    Text(form.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text("\(form.questions.count) questions")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Arrow
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func iconForForm(_ formName: String) -> String {
        switch formName {
        case "Job Application": return "briefcase.fill"
        case "Medical Intake": return "cross.case.fill"
        case "Event Registration": return "party.popper.fill"
        case "Camera Form Experience": return "camera.fill"
        default: return "doc.text.fill"
        }
    }
}

#Preview {
    let sampleForm = CustomForm(
        name: "Sample Form",
        questions: [
            Question(questionText: "What is your name?", keyword: "Name"),
            Question(questionText: "What is your email?", keyword: "Email")
        ],
        gradient: [Color.blue, Color.cyan]
    )
    
    FormCard(form: sampleForm) {
        print("Form tapped")
    }
    .padding()
}
