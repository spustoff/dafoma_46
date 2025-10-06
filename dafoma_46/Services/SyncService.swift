//
//  SyncService.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import Foundation
import SwiftUI

class SyncService: ObservableObject {
    static let shared = SyncService()
    
    @AppStorage("onboarding_completed") var onboardingCompleted: Bool = false
    @AppStorage("user_name") var userName: String = ""
    @AppStorage("notifications_enabled") var notificationsEnabled: Bool = true
    @AppStorage("dark_mode_enabled") var darkModeEnabled: Bool = false
    @AppStorage("app_theme") var appTheme: String = "default"
    
    private init() {}
    
    // MARK: - Onboarding Management
    func completeOnboarding() {
        onboardingCompleted = true
    }
    
    func resetOnboarding() {
        onboardingCompleted = false
    }
    
    // MARK: - User Settings
    func updateUserName(_ name: String) {
        userName = name
    }
    
    func toggleNotifications() {
        notificationsEnabled.toggle()
    }
    
    func toggleDarkMode() {
        darkModeEnabled.toggle()
    }
    
    func updateTheme(_ theme: String) {
        appTheme = theme
    }
    
    // MARK: - Reset Settings
    func resetAllSettings() {
        onboardingCompleted = false
        userName = ""
        notificationsEnabled = true
        darkModeEnabled = false
        appTheme = "default"
    }
}

