//
//  SettingsView.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var syncService = SyncService.shared
    @StateObject private var taskViewModel = TaskViewModel()
    @State private var showingDeleteConfirmation = false
    @State private var showingAbout = false
    @State private var userName = ""
    
    var body: some View {
        ZStack {
            Color(hex: "#3e4464")
                .ignoresSafeArea(.all)
            
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Section
                    profileSectionView
                    
                    // App Settings
                    appSettingsSectionView
                    
                    // Data Management
                    dataManagementSectionView
                    
                    // About Section
                    aboutSectionView
                    
                    // Danger Zone
                    dangerZoneSectionView
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
        }
        .onAppear {
            userName = syncService.userName
        }
        .sheet(isPresented: $showingAbout) {
            AboutView()
        }
        .alert("Delete All Data", isPresented: $showingDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                deleteAllData()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This will permanently delete all your tasks, notes, and time tracking data. This action cannot be undone.")
        }
    }
    
    private var profileSectionView: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Text("Settings")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Spacer()
            }
            
            // Profile Card
            VStack(spacing: 16) {
                // Avatar
                Circle()
                    .fill(Color(hex: "#fcc418"))
                    .frame(width: 80, height: 80)
                    .overlay(
                        Text(userName.isEmpty ? "U" : String(userName.prefix(1)).uppercased())
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(Color(hex: "#3e4464"))
                    )
                
                // Name Input
                VStack(spacing: 8) {
                    Text("Your Name")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                    
                    TextField("Enter your name", text: $userName)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white.opacity(0.1))
                        )
                        .onSubmit {
                            syncService.updateUserName(userName)
                        }
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white.opacity(0.1))
            )
        }
    }
    
    private var appSettingsSectionView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("App Settings")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                
                SettingsRow(
                    icon: "paintbrush.fill",
                    title: "App Theme",
                    subtitle: "Customize your experience",
                    action: {
                        Picker("Theme", selection: Binding(
                            get: { syncService.appTheme },
                            set: { syncService.updateTheme($0) }
                        )) {
                            Text("Default").tag("default")
                            Text("Minimal").tag("minimal")
                            Text("Colorful").tag("colorful")
                        }
                        .pickerStyle(MenuPickerStyle())
                        .foregroundColor(Color(hex: "#fcc418"))
                    }
                )
            }
        }
    }
    
    private var dataManagementSectionView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Data Management")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                SettingsRow(
                    icon: "icloud.fill",
                    title: "Local Storage",
                    subtitle: "All data is stored locally on your device",
                    showChevron: false
                )
                
                SettingsRow(
                    icon: "arrow.clockwise",
                    title: "Reset Onboarding",
                    subtitle: "Show the welcome screens again",
                    action: {
                        Button("Reset") {
                            syncService.resetOnboarding()
                        }
                        .foregroundColor(Color(hex: "#fcc418"))
                        .font(.system(size: 16, weight: .medium))
                    }
                )
            }
        }
    }
    
    private var aboutSectionView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("About")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
            
            VStack(spacing: 12) {
                SettingsRow(
                    icon: "info.circle.fill",
                    title: "About AviPlanIt",
                    subtitle: "Version 1.0",
                    action: {
                        Button(action: { showingAbout = true }) {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                        }
                    }
                )
            }
        }
    }
    
    private var dangerZoneSectionView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Danger Zone")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.red)
            
            VStack(spacing: 12) {
                SettingsRow(
                    icon: "trash.fill",
                    title: "Delete All Data",
                    subtitle: "Permanently remove all your data",
                    iconColor: .red,
                    action: {
                        Button("Delete") {
                            showingDeleteConfirmation = true
                        }
                        .foregroundColor(.red)
                        .font(.system(size: 16, weight: .medium))
                    }
                )
            }
        }
    }
    
    private func deleteAllData() {
        // Reset all data
        DataService.shared.resetAllData()
        syncService.resetAllSettings()
        
        // Show success feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
}

struct SettingsRow<Content: View>: View {
    let icon: String
    let title: String
    let subtitle: String
    var iconColor: Color = Color(hex: "#fcc418")
    var showChevron: Bool = true
    var action: (() -> Content)?
    
    init(icon: String, title: String, subtitle: String, iconColor: Color = Color(hex: "#fcc418"), showChevron: Bool = true, @ViewBuilder action: @escaping () -> Content) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.iconColor = iconColor
        self.showChevron = showChevron
        self.action = action
    }
    
    init(icon: String, title: String, subtitle: String, iconColor: Color = Color(hex: "#fcc418"), showChevron: Bool = true) where Content == EmptyView {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.iconColor = iconColor
        self.showChevron = showChevron
        self.action = nil
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(iconColor)
                .frame(width: 24, height: 24)
            
            // Content
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(2)
            }
            
            Spacer()
            
            // Action or Chevron
            if let action = action {
                action()
            } else if showChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.1))
        )
    }
}

struct AboutView: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "#3e4464")
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // App Icon and Name
                        VStack(spacing: 16) {
                            Image(systemName: "airplane.departure")
                                .font(.system(size: 80))
                                .foregroundColor(Color(hex: "#fcc418"))
                            
                            Text("AviPlanIt")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                            
                            Text("Version 1.0")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        .padding(.top, 20)
                        
                        // Description
                        VStack(alignment: .leading, spacing: 16) {
                            Text("About AviPlanIt")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("AviPlanIt is your ultimate productivity companion, designed to help you plan, organize, and track your daily activities with ease. Whether you're managing tasks, taking notes, or tracking time, AviPlanIt provides a seamless and intuitive experience.")
                                .font(.system(size: 16))
                                .foregroundColor(.white.opacity(0.8))
                                .lineSpacing(4)
                        }
                        
                        // Features
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Key Features")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                            
                            VStack(spacing: 12) {
                                FeatureRow(
                                    icon: "checkmark.circle.fill",
                                    title: "Task Management",
                                    description: "Create, organize, and prioritize your tasks with gesture-based controls"
                                )
                                
                                FeatureRow(
                                    icon: "doc.text",
                                    title: "Dynamic Note Taking",
                                    description: "Capture your ideas with rich text support and easy sharing"
                                )
                                
                                FeatureRow(
                                    icon: "timer",
                                    title: "Time Tracking",
                                    description: "Monitor your productivity with beautiful time tracking tools"
                                )
                                
                                FeatureRow(
                                    icon: "clock",
                                    title: "Interactive Timeline",
                                    description: "View your day at a glance with comprehensive timeline views"
                                )
                            }
                        }
                        
                        // Privacy
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Privacy & Data")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("Your privacy is important to us. All your data is stored locally on your device and never shared with third parties. AviPlanIt works completely offline, ensuring your information stays private and secure.")
                                .font(.system(size: 16))
                                .foregroundColor(.white.opacity(0.8))
                                .lineSpacing(4)
                        }
                        
                        // Credits
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Credits")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("Developed with ❤️ using SwiftUI\nDesigned following Apple's Human Interface Guidelines")
                                .font(.system(size: 16))
                                .foregroundColor(.white.opacity(0.8))
                                .lineSpacing(4)
                                .multilineTextAlignment(.center)
                        }
                        
                        Spacer(minLength: 50)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Done") {
                    presentationMode.wrappedValue.dismiss()
                }
                .foregroundColor(Color(hex: "#fcc418"))
            )
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(Color(hex: "#3cc45b"))
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                Text(description)
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.7))
                    .lineSpacing(2)
            }
        }
        .padding(.vertical, 8)
    }
}

#Preview {
    SettingsView()
}
