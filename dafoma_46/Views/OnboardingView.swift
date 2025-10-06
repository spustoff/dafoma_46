//
//  OnboardingView.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var syncService = SyncService.shared
    @State private var currentPage = 0
    @State private var animateContent = false
    @State private var showGetStarted = false
    
    private let pages = [
        OnboardingPage(
            title: "Welcome to AviPlanIt",
            description: "Your ultimate productivity companion for planning, note-taking, and time management",
            imageName: "airplane.departure",
            color: Color(hex: "#3cc45b")
        ),
        OnboardingPage(
            title: "Organize Your Tasks",
            description: "Create, prioritize, and manage your tasks with intuitive gesture-based controls",
            imageName: "checkmark.circle.fill",
            color: Color(hex: "#fcc418")
        ),
        OnboardingPage(
            title: "Capture Your Ideas",
            description: "Take rich notes with formatting support and easy sharing options",
            imageName: "doc.text",
            color: Color(hex: "#3cc45b")
        ),
        OnboardingPage(
            title: "Build Better Habits",
            description: "Track daily habits and build positive routines with streak tracking",
            imageName: "target",
            color: Color(hex: "#fcc418")
        ),
        OnboardingPage(
            title: "Track Your Mood",
            description: "Monitor your emotional wellbeing and discover patterns in your daily life",
            imageName: "heart",
            color: Color(hex: "#3cc45b")
        ),
        OnboardingPage(
            title: "Interactive Timeline",
            description: "View your day at a glance with our comprehensive timeline view",
            imageName: "clock",
            color: Color(hex: "#fcc418")
        )
    ]
    
    var body: some View {
        ZStack {
            Color(hex: "#3e4464")
                .ignoresSafeArea(.all)
            
            VStack(spacing: 0) {
                // Page Content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(
                            page: pages[index],
                            animateContent: animateContent
                        )
                        .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.5), value: currentPage)
                
                // Bottom Section
                VStack(spacing: 30) {
                    // Page Indicator
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Circle()
                                .fill(currentPage == index ? Color(hex: "#fcc418") : Color.white.opacity(0.3))
                                .frame(width: 8, height: 8)
                                .scaleEffect(currentPage == index ? 1.2 : 1.0)
                                .animation(.spring(response: 0.3), value: currentPage)
                        }
                    }
                    
                    // Navigation Buttons
                    HStack {
                        if currentPage > 0 {
                            Button("Previous") {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    currentPage -= 1
                                }
                            }
                            .foregroundColor(.white.opacity(0.7))
                        }
                        
                        Spacer()
                        
                        if currentPage < pages.count - 1 {
                            Button("Next") {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    currentPage += 1
                                }
                            }
                            .foregroundColor(Color(hex: "#fcc418"))
                            .font(.system(size: 16, weight: .semibold))
                        } else {
                            Button("Get Started") {
                                completeOnboarding()
                            }
                            .foregroundColor(.white)
                            .font(.system(size: 18, weight: .bold))
                            .padding(.horizontal, 30)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 25)
                                    .fill(Color(hex: "#fcc418"))
                            )
                            .scaleEffect(showGetStarted ? 1.0 : 0.8)
                            .opacity(showGetStarted ? 1.0 : 0.0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.6), value: showGetStarted)
                        }
                    }
                    .padding(.horizontal, 40)
                }
                .padding(.bottom, 50)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8).delay(0.2)) {
                animateContent = true
            }
        }
        .onChange(of: currentPage) { newValue in
            if newValue == pages.count - 1 {
                withAnimation(.easeInOut(duration: 0.5).delay(0.3)) {
                    showGetStarted = true
                }
            } else {
                showGetStarted = false
            }
        }
    }
    
    private func completeOnboarding() {
        withAnimation(.easeInOut(duration: 0.5)) {
            syncService.completeOnboarding()
        }
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    let animateContent: Bool
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Icon
            Image(systemName: page.imageName)
                .font(.system(size: 80, weight: .light))
                .foregroundColor(page.color)
                .scaleEffect(animateContent ? 1.0 : 0.5)
                .opacity(animateContent ? 1.0 : 0.0)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1), value: animateContent)
            
            VStack(spacing: 20) {
                // Title
                Text(page.title)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .offset(y: animateContent ? 0 : 30)
                    .opacity(animateContent ? 1.0 : 0.0)
                    .animation(.easeOut(duration: 0.6).delay(0.3), value: animateContent)
                
                // Description
                Text(page.description)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
                    .padding(.horizontal, 40)
                    .offset(y: animateContent ? 0 : 30)
                    .opacity(animateContent ? 1.0 : 0.0)
                    .animation(.easeOut(duration: 0.6).delay(0.5), value: animateContent)
            }
            
            Spacer()
        }
    }
}

struct OnboardingPage {
    let title: String
    let description: String
    let imageName: String
    let color: Color
}

// Color extension for hex colors
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    OnboardingView()
}
