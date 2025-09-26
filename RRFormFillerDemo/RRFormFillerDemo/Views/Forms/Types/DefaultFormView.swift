//
//  DefaultFormView.swift
//  RRFormFillerDemo
//
//  Created by Rajasekhar on 28/09/25.
//

import SwiftUI
import RRFormFiller

struct DefaultFormView: View {
    let form: CustomForm
    @ObservedObject var formFiller: FormFillerManager
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: form.gradient.map { $0.opacity(0.1) }),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Text(form.name)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(
                            LinearGradient(
                                gradient: Gradient(colors: form.gradient),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    
                    if let session = formFiller.currentSession {
                        Text("\(Int(session.completionPercentage * 100))% Complete")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        ProgressView(value: session.completionPercentage)
                            .progressViewStyle(LinearProgressViewStyle())
                    }
                }
                .padding()
                
                Spacer()
                
                VStack(spacing: 16) {
                    Button(action: toggleListening) {
                        HStack {
                            Image(systemName: formFiller.isListening ? "mic.slash.fill" : "mic.fill")
                            Text(formFiller.isListening ? "Stop" : "Start Listening")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: formFiller.isListening ? [Color.red, Color.pink] : form.gradient),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                    }
                    .disabled(formFiller.currentSession?.isComplete == true)
                    
                    Button("End Session") {
                        formFiller.endSession()
                    }
                    .buttonStyle(.bordered)
                    .disabled(formFiller.currentSession == nil)
                }
                .padding()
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
}
