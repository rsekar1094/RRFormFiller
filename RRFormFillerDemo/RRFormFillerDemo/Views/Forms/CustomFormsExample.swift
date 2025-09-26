//
//  CustomFormsExample.swift
//  RRFormFillerDemo
//
//  Created by Rajasekhar on 26/09/25.
//

import SwiftUI
import RRFormFiller

struct CustomFormsExample: View {
    @State private var customForms: [CustomForm] = [
        CustomForm(
            name: "Job Application",
            questions: [
                Question(questionText: "What is your full name?", keyword: "Name"),
                Question(questionText: "What is your email address?", keyword: "Email"),
                Question(questionText: "What is your phone number?", keyword: "Phone"),
                Question(questionText: "What is your current job title?", keyword: "JobTitle"),
                Question(questionText: "How many years of experience do you have?", keyword: "Experience")
            ],
            gradient: [Color.blue, Color.cyan]
        ),
        CustomForm(
            name: "Medical Intake",
            questions: [
                Question(questionText: "What is your full name?", keyword: "Name"),
                Question(questionText: "What is your date of birth?", keyword: "DOB"),
                Question(questionText: "What is your phone number?", keyword: "Phone"),
                Question(questionText: "Do you have any allergies?", keyword: "Allergies"),
                Question(questionText: "What medications are you currently taking?", keyword: "Medications")
            ],
            gradient: [Color.green, Color.mint]
        ),
        CustomForm(
            name: "Event Registration",
            questions: [
                Question(questionText: "What is your full name?", keyword: "Name"),
                Question(questionText: "What is your email address?", keyword: "Email"),
                Question(questionText: "What is your phone number?", keyword: "Phone"),
                Question(questionText: "How many guests will you bring?", keyword: "Guests"),
                Question(questionText: "Do you have any dietary restrictions?", keyword: "Dietary")
            ],
            gradient: [Color.orange, Color.yellow]
        ),
        CustomForm(
            name: "Camera Form Experience",
            questions: [
                Question(questionText: "What is your full name?", keyword: "Name"),
                Question(questionText: "What is your email address?", keyword: "Email"),
                Question(questionText: "What is your phone number?", keyword: "Phone"),
                Question(questionText: "What is your age?", keyword: "Age"),
                Question(questionText: "What city do you live in?", keyword: "City"),
                Question(questionText: "What is your occupation?", keyword: "Job"),
                Question(questionText: "What is your height?", keyword: "Height"),
                Question(questionText: "What is your Gender?", keyword: "Gender"),
                Question(questionText: "What is your Qualifications?", keyword: "Qualification"),
                Question(questionText: "What is your Hobbies?", keyword: "Hobbies"),
                Question(questionText: "What is your Interests?", keyword: "Interests")
            ],
            gradient: [Color.purple, Color.pink]
        )
    ]
    @State private var selectedForm: CustomForm?
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.indigo.opacity(0.1),
                    Color.blue.opacity(0.1),
                    Color.cyan.opacity(0.1)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.indigo, Color.blue]),
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 80, height: 80)
                                .shadow(color: .indigo.opacity(0.3), radius: 10, x: 0, y: 5)
                            
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.white)
                        }
                        
                        VStack(spacing: 8) {
                            Text("Form Examples")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundStyle(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.indigo, Color.blue]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                            
                            Text("Try different form layouts and UI designs")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(.top, 20)
                    
                    // Forms List
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Available Forms")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .padding(.horizontal)
                        
                        LazyVStack(spacing: 16) {
                            ForEach(customForms) { form in
                                FormCard(form: form) {
                                    selectedForm = form
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    Spacer(minLength: 50)
                }
            }
        }
        .navigationTitle("Form Examples")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedForm) { form in
            FormFillingView(form: form)
        }
    }
}

#Preview {
    NavigationView {
        CustomFormsExample()
    }
}
