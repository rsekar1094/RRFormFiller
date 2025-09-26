//
//  MainNavigationView.swift
//  RRFormFillerDemo
//
//  Created by Rajasekhar on 26/09/25.
//

import SwiftUI

struct MainNavigationView: View {
    var body: some View {
        NavigationView {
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
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header Section
                        VStack(spacing: 16) {
                            // App Icon/Logo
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
                                Text("RRFormFiller")
                                    .font(.largeTitle)
                                    .fontWeight(.bold)
                                    .foregroundStyle(
                                        LinearGradient(
                                            gradient: Gradient(colors: [Color.blue, Color.purple]),
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                
                                Text("Voice-Powered Form Filling with AI")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .padding(.top, 20)
                        
                        // Examples Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Examples")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                                .padding(.horizontal)
                            
                            LazyVStack(spacing: 16) {
                                NavigationLink(destination: MainDemoView()) {
                                    GradientCard(
                                        title: "Main Demo",
                                        subtitle: "Complete form filling experience with progress tracking",
                                        icon: "doc.text.fill",
                                        gradient: [Color.blue, Color.cyan]
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                                
                                NavigationLink(destination: CustomFormsExample()) {
                                    GradientCard(
                                        title: "Custom Forms",
                                        subtitle: "Try different form layouts: Job Application, Medical Intake, Event Registration, and AR Experience",
                                        icon: "plus.circle.fill",
                                        gradient: [Color.indigo, Color.blue]
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                            .padding(.horizontal)
                        }
                        
                        // About Section
                        VStack(spacing: 16) {
                            Text("About")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                                .padding(.horizontal)
                            
                            HStack(spacing: 16) {
                                Image(systemName: "info.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.blue)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("RRFormFiller")
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    
                                    Text("Revolutionary voice-powered form filling technology that makes data entry effortless and accurate.")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .lineLimit(3)
                                }
                                
                                Spacer()
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(.systemBackground))
                                    .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
                            )
                            .padding(.horizontal)
                        }
                        
                        Spacer(minLength: 50)
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
}

#Preview {
    MainNavigationView()
}
