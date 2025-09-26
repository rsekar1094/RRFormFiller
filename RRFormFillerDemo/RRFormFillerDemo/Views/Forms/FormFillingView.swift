//
//  FormFillingView.swift
//  RRFormFillerDemo
//
//  Created by Rajasekhar on 28/09/25.
//

import SwiftUI
import RRFormFiller

struct FormFillingView: View {
    @StateObject private var formFiller = RRFormFiller.createManager()

    let form: CustomForm
    @Environment(\.dismiss) private var dismiss
    @State private var showingSummary = false
    
    var body: some View {
        NavigationView {
            Group {
                switch form.name {
                case "Job Application":
                    JobApplicationFormView(form: form, formFiller: formFiller)
                case "Medical Intake":
                    MedicalIntakeFormView(form: form, formFiller: formFiller)
                case "Event Registration":
                    EventRegistrationFormView(form: form, formFiller: formFiller)
                case "Camera Form Experience":
                    CameraFormView(form: form, formFiller: formFiller)
                default:
                    DefaultFormView(form: form, formFiller: formFiller)
                }
            }
            .navigationTitle("Fill Form")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                formFiller.startSession(with: form.questions)
            }
            .onReceive(formFiller.$currentState) { currentState in
                if currentState == .completed {
                    showingSummary = true
                }
            }
            .sheet(isPresented: $showingSummary) {
                SummaryView(session: formFiller.currentSession)
            }
        }
    }
}
