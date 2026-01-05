//
//  WeatherBadgeCard.swift
//  diabete- care
//
//  Weather badge component for home screen header
//  Shows temperature, location, and weather icon
//

import SwiftUI

struct WeatherBadgeCard: View {
    @Environment(\.colorScheme) var colorScheme
    
    let temperature: Int
    let location: String
    let weatherCondition: WeatherCondition
    
    init(temperature: Int = 22, location: String = "Hyderabad", weatherCondition: WeatherCondition = .sunny) {
        self.temperature = temperature
        self.location = location
        self.weatherCondition = weatherCondition
    }
    
    var body: some View {
        HStack(spacing: 8) {
            // Weather icon in circle
            ZStack {
                Circle()
                    .fill(Color.gray.opacity(0.08))
                    .frame(width: 32, height: 32)
                
                Image(systemName: weatherCondition.iconName)
                    .font(.system(size: 16))
                    .foregroundColor(weatherCondition.iconColor)
            }
            
            // Temperature and location
            VStack(alignment: .leading, spacing: 1) {
                Text("\(temperature)°C")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(DesignSystem.Colors.gray80)
                
                Text(location)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(DesignSystem.Colors.gray60)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .frame(height: 44)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(colorScheme == .dark ? Color(red: 0.15, green: 0.15, blue: 0.16) : Color.white)
                .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 2)
        )
    }
}

// MARK: - Weather Condition Enum

enum WeatherCondition {
    case sunny
    case cloudy
    case partlyCloudy
    case rainy
    case stormy
    case snowy
    case foggy
    
    var iconName: String {
        switch self {
        case .sunny: return "sun.max.fill"
        case .cloudy: return "cloud.fill"
        case .partlyCloudy: return "cloud.sun.fill"
        case .rainy: return "cloud.rain.fill"
        case .stormy: return "cloud.bolt.rain.fill"
        case .snowy: return "cloud.snow.fill"
        case .foggy: return "cloud.fog.fill"
        }
    }
    
    var iconColor: Color {
        switch self {
        case .sunny: return Color(red: 1.0, green: 0.8, blue: 0.0) // Yellow
        case .cloudy: return Color.gray
        case .partlyCloudy: return Color(red: 1.0, green: 0.75, blue: 0.3)
        case .rainy: return Color(red: 0.4, green: 0.6, blue: 0.9)
        case .stormy: return Color(red: 0.5, green: 0.5, blue: 0.7)
        case .snowy: return Color(red: 0.7, green: 0.85, blue: 1.0)
        case .foggy: return Color.gray.opacity(0.7)
        }
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        WeatherBadgeCard()
        WeatherBadgeCard(temperature: 28, location: "Mumbai", weatherCondition: .partlyCloudy)
        WeatherBadgeCard(temperature: 15, location: "Delhi", weatherCondition: .rainy)
    }
    .padding()
    .background(Color.gray.opacity(0.1))
}
