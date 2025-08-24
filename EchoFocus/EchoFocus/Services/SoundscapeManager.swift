import Foundation
import SwiftUI

/// Manages soundscapes for the app
class SoundscapeManager {
    // MARK: - Private Properties
    
    /// The key for storing favorite soundscapes
    private let favoritesKey = "com.echofocus.favoriteSoundscapes"
    
    /// The key for storing user ratings
    private let ratingsKey = "com.echofocus.soundscapeRatings"
    
    /// The key for storing usage counts
    private let usageCountKey = "com.echofocus.soundscapeUsageCounts"
    
    // MARK: - Public Methods
    
    /// Load all available soundscapes
    /// - Returns: Array of soundscapes
    func loadSoundscapes() -> [Soundscape] {
        // In a real app, this would load from a database or files
        // For now, we'll create some sample soundscapes
        
        let ratings = loadRatings()
        let usageCounts = loadUsageCounts()
        
        var soundscapes: [Soundscape] = []
        
        // White/Pink Noise soundscapes
        soundscapes.append(
            Soundscape(
                id: UUID(uuidString: "A1B2C3D4-E5F6-47A8-B9C0-D1E2F3A4B5C6") ?? UUID(),
                name: "Pure White",
                description: "Clean, consistent white noise that masks a wide range of distractions",
                type: .whitePink,
                intensity: .moderate,
                audioFileName: "pure_white",
                imageName: "white_noise",
                isPremium: false,
                userRating: ratings["Pure White"],
                usageCount: usageCounts["Pure White"] ?? 0
            )
        )
        
        soundscapes.append(
            Soundscape(
                id: UUID(uuidString: "B2C3D4E5-F6A7-48B9-C0D1-E2F3A4B5C6D7") ?? UUID(),
                name: "Pink Cascade",
                description: "Gentle pink noise with a natural frequency falloff that's easy on the ears",
                type: .whitePink,
                intensity: .gentle,
                audioFileName: "pink_cascade",
                imageName: "pink_noise",
                isPremium: false,
                userRating: ratings["Pink Cascade"],
                usageCount: usageCounts["Pink Cascade"] ?? 0
            )
        )
        
        // Brown Noise soundscapes
        soundscapes.append(
            Soundscape(
                id: UUID(uuidString: "C3D4E5F6-A7B8-49C0-D1E2-F3A4B5C6D7E8") ?? UUID(),
                name: "Deep Brown",
                description: "Rich, low-frequency focused noise that's perfect for deep concentration",
                type: .brown,
                intensity: .strong,
                audioFileName: "deep_brown",
                imageName: "brown_noise",
                isPremium: false,
                userRating: ratings["Deep Brown"],
                usageCount: usageCounts["Deep Brown"] ?? 0
            )
        )
        
        soundscapes.append(
            Soundscape(
                id: UUID(uuidString: "D4E5F6A7-B8C9-4AD0-E1F2-A3B4C5D6E7F8") ?? UUID(),
                name: "Gentle Rumble",
                description: "Soft brown noise that creates a gentle background ambience",
                type: .brown,
                intensity: .gentle,
                audioFileName: "gentle_rumble",
                imageName: "gentle_brown",
                isPremium: false,
                userRating: ratings["Gentle Rumble"],
                usageCount: usageCounts["Gentle Rumble"] ?? 0
            )
        )
        
        // Ambient soundscapes
        soundscapes.append(
            Soundscape(
                id: UUID(uuidString: "E5F6A7B8-C9D0-4BE1-F2A3-B4C5D6E7F8A9") ?? UUID(),
                name: "Cosmic Hum",
                description: "Ethereal ambient tones inspired by the sounds of space",
                type: .ambient,
                intensity: .moderate,
                audioFileName: "cosmic_hum",
                imageName: "cosmic",
                isPremium: true,
                userRating: ratings["Cosmic Hum"],
                usageCount: usageCounts["Cosmic Hum"] ?? 0
            )
        )
        
        soundscapes.append(
            Soundscape(
                id: UUID(uuidString: "F6A7B8C9-D0E1-4CF2-A3B4-C5D6E7F8A9B0") ?? UUID(),
                name: "Distant Shores",
                description: "Subtle ambient soundscape with gentle waves and distant tones",
                type: .ambient,
                intensity: .gentle,
                audioFileName: "distant_shores",
                imageName: "shores",
                isPremium: true,
                userRating: ratings["Distant Shores"],
                usageCount: usageCounts["Distant Shores"] ?? 0
            )
        )
        
        // Nature soundscapes
        soundscapes.append(
            Soundscape(
                id: UUID(uuidString: "A7B8C9D0-E1F2-4DA3-B4C5-D6E7F8A9B0C1") ?? UUID(),
                name: "Rainfall",
                description: "Consistent, gentle rainfall without thunder or distractions",
                type: .nature,
                intensity: .moderate,
                audioFileName: "rainfall",
                imageName: "rain",
                isPremium: false,
                userRating: ratings["Rainfall"],
                usageCount: usageCounts["Rainfall"] ?? 0
            )
        )
        
        soundscapes.append(
            Soundscape(
                id: UUID(uuidString: "B8C9D0E1-F2A3-4EB4-C5D6-E7F8A9B0C1D2") ?? UUID(),
                name: "Forest Morning",
                description: "Peaceful forest ambience with distant birdsong and gentle breeze",
                type: .nature,
                intensity: .gentle,
                audioFileName: "forest_morning",
                imageName: "forest",
                isPremium: true,
                userRating: ratings["Forest Morning"],
                usageCount: usageCounts["Forest Morning"] ?? 0
            )
        )
        
        // Active Cancellation soundscapes
        soundscapes.append(
            Soundscape(
                id: UUID(uuidString: "C9D0E1F2-A3B4-4FC5-D6E7-F8A9B0C1D2E3") ?? UUID(),
                name: "Adaptive Shield",
                description: "Intelligent noise cancellation that adapts to your environment",
                type: .active,
                intensity: .strong,
                audioFileName: "adaptive_shield",
                imageName: "shield",
                isPremium: true,
                userRating: ratings["Adaptive Shield"],
                usageCount: usageCounts["Adaptive Shield"] ?? 0
            )
        )
        
        soundscapes.append(
            Soundscape(
                id: UUID(uuidString: "D0E1F2A3-B4C5-40D6-E7F8-A9B0C1D2E3F4") ?? UUID(),
                name: "Focus Bubble",
                description: "Creates a bubble of calm by actively cancelling speech and distractions",
                type: .active,
                intensity: .moderate,
                audioFileName: "focus_bubble",
                imageName: "bubble",
                isPremium: true,
                userRating: ratings["Focus Bubble"],
                usageCount: usageCounts["Focus Bubble"] ?? 0
            )
        )
        
        // Custom soundscapes
        soundscapes.append(
            Soundscape(
                id: UUID(uuidString: "E1F2A3B4-C5D6-41E7-F8A9-B0C1D2E3F4A5") ?? UUID(),
                name: "Custom Mix",
                description: "Your personalized soundscape with custom settings",
                type: .custom,
                intensity: .moderate,
                audioFileName: "custom_mix",
                imageName: "custom",
                isPremium: false,
                userRating: ratings["Custom Mix"],
                usageCount: usageCounts["Custom Mix"] ?? 0
            )
        )
        
        return soundscapes
    }
    
    /// Load favorite soundscapes
    /// - Returns: Array of favorite soundscapes
    func loadFavoriteSoundscapes() -> [Soundscape] {
        // Load all soundscapes
        let allSoundscapes = loadSoundscapes()
        
        // Load favorite IDs from UserDefaults
        guard let data = UserDefaults.standard.data(forKey: favoritesKey),
              let favoriteIDs = try? JSONDecoder().decode([UUID].self, from: data) else {
            return []
        }
        
        // Filter soundscapes by favorite IDs
        return allSoundscapes.filter { soundscape in
            favoriteIDs.contains(soundscape.id)
        }
    }
    
    /// Save favorite soundscapes
    /// - Parameter favorites: The soundscapes to save as favorites
    func saveFavoriteSoundscapes(_ favorites: [Soundscape]) {
        // Extract IDs from soundscapes
        let favoriteIDs = favorites.map { $0.id }
        
        // Save to UserDefaults
        if let data = try? JSONEncoder().encode(favoriteIDs) {
            UserDefaults.standard.set(data, forKey: favoritesKey)
        }
    }
    
    /// Record usage of a soundscape
    /// - Parameter soundscape: The soundscape that was used
    func recordUsage(of soundscape: Soundscape) {
        var usageCounts = loadUsageCounts()
        
        // Increment usage count
        let currentCount = usageCounts[soundscape.name] ?? 0
        usageCounts[soundscape.name] = currentCount + 1
        
        // Save updated counts
        if let data = try? JSONEncoder().encode(usageCounts) {
            UserDefaults.standard.set(data, forKey: usageCountKey)
        }
    }
    
    /// Save a rating for a soundscape
    /// - Parameters:
    ///   - rating: The rating (1-5)
    ///   - soundscape: The soundscape to rate
    func saveRating(_ rating: Int, for soundscape: Soundscape) {
        var ratings = loadRatings()
        
        // Save rating
        ratings[soundscape.name] = rating
        
        // Save updated ratings
        if let data = try? JSONEncoder().encode(ratings) {
            UserDefaults.standard.set(data, forKey: ratingsKey)
        }
    }
    
    /// Get recommended soundscapes for an environment
    /// - Parameter environment: The environment profile
    /// - Returns: Array of recommended soundscapes
    func getRecommendedSoundscapes(for environment: EnvironmentProfile) -> [Soundscape] {
        let allSoundscapes = loadSoundscapes()
        
        // Get recommended soundscape types from environment
        let recommendedTypes = environment.recommendedSoundscapeTypes
        
        // Filter soundscapes by recommended types
        let recommended = allSoundscapes.filter { soundscape in
            recommendedTypes.contains(soundscape.type)
        }
        
        // Sort by usage count (most used first)
        return recommended.sorted { $0.usageCount > $1.usageCount }
    }
    
    // MARK: - Private Methods
    
    /// Load soundscape ratings from storage
    /// - Returns: Dictionary of soundscape names to ratings
    private func loadRatings() -> [String: Int] {
        guard let data = UserDefaults.standard.data(forKey: ratingsKey),
              let ratings = try? JSONDecoder().decode([String: Int].self, from: data) else {
            return [:]
        }
        
        return ratings
    }
    
    /// Load soundscape usage counts from storage
    /// - Returns: Dictionary of soundscape names to usage counts
    private func loadUsageCounts() -> [String: Int] {
        guard let data = UserDefaults.standard.data(forKey: usageCountKey),
              let usageCounts = try? JSONDecoder().decode([String: Int].self, from: data) else {
            return [:]
        }
        
        return usageCounts
    }
}

