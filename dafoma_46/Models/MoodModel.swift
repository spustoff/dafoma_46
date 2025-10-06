//
//  MoodModel.swift
//  AviPlanIt
//
//  Created by Вячеслав on 9/26/25.
//

import Foundation

struct MoodEntry: Identifiable, Codable {
    let id = UUID()
    var mood: MoodType
    var energy: Int // 1-5 scale
    var stress: Int // 1-5 scale
    var note: String
    var date: Date
    var activities: [String]
    var weather: WeatherType?
    
    init(mood: MoodType, energy: Int = 3, stress: Int = 3, note: String = "", activities: [String] = [], weather: WeatherType? = nil) {
        self.mood = mood
        self.energy = energy
        self.stress = stress
        self.note = note
        self.date = Date()
        self.activities = activities
        self.weather = weather
    }
}

enum MoodType: String, CaseIterable, Codable {
    case veryHappy = "Very Happy"
    case happy = "Happy"
    case neutral = "Neutral"
    case sad = "Sad"
    case verySad = "Very Sad"
    case anxious = "Anxious"
    case excited = "Excited"
    case calm = "Calm"
    case angry = "Angry"
    case grateful = "Grateful"
    
    var emoji: String {
        switch self {
        case .veryHappy:
            return "😄"
        case .happy:
            return "😊"
        case .neutral:
            return "😐"
        case .sad:
            return "😢"
        case .verySad:
            return "😭"
        case .anxious:
            return "😰"
        case .excited:
            return "🤩"
        case .calm:
            return "😌"
        case .angry:
            return "😠"
        case .grateful:
            return "🙏"
        }
    }
    
    var color: String {
        switch self {
        case .veryHappy, .happy, .excited, .grateful:
            return "#3cc45b"
        case .neutral, .calm:
            return "#fcc418"
        case .sad, .verySad, .anxious, .angry:
            return "#ff6b35"
        }
    }
    
    var value: Int {
        switch self {
        case .verySad:
            return 1
        case .sad, .angry:
            return 2
        case .neutral, .anxious:
            return 3
        case .happy, .calm:
            return 4
        case .veryHappy, .excited, .grateful:
            return 5
        }
    }
}

enum WeatherType: String, CaseIterable, Codable {
    case sunny = "Sunny"
    case cloudy = "Cloudy"
    case rainy = "Rainy"
    case snowy = "Snowy"
    case stormy = "Stormy"
    case foggy = "Foggy"
    
    var icon: String {
        switch self {
        case .sunny:
            return "sun.max.fill"
        case .cloudy:
            return "cloud.fill"
        case .rainy:
            return "cloud.rain.fill"
        case .snowy:
            return "cloud.snow.fill"
        case .stormy:
            return "cloud.bolt.fill"
        case .foggy:
            return "cloud.fog.fill"
        }
    }
}

struct MoodAnalytics {
    let averageMood: Double
    let moodTrend: MoodTrend
    let mostCommonMood: MoodType
    let energyAverage: Double
    let stressAverage: Double
    let totalEntries: Int
    let streakDays: Int
}

enum MoodTrend {
    case improving
    case declining
    case stable
    
    var description: String {
        switch self {
        case .improving:
            return "Your mood is trending upward! 📈"
        case .declining:
            return "Consider self-care activities 💙"
        case .stable:
            return "Your mood is stable 😌"
        }
    }
    
    var color: String {
        switch self {
        case .improving:
            return "#3cc45b"
        case .declining:
            return "#ff6b35"
        case .stable:
            return "#fcc418"
        }
    }
}
