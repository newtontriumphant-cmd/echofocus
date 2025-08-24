import Foundation
import SwiftUI

/// Represents a soundscape for focus enhancement
struct Soundscape: Identifiable, Codable, Equatable {
    /// Unique identifier for the soundscape
    let id: UUID
    
    /// The name of the soundscape
    let name: String
    
    /// A description of the soundscape
    let description: String
    
    /// The type of soundscape
    let type: SoundscapeType
    
    /// The intensity level of the soundscape
    let intensity: SoundscapeIntensity
    
    /// The audio file name for this soundscape
    let audioFileName: String
    
    /// The image name for this soundscape
    let imageName: String
    
    /// Whether this is a premium soundscape
    let isPremium: Bool
    
    /// User rating of this soundscape (1-5)
    var userRating: Int?
    
    /// The number of times this soundscape has been used
    var usageCount: Int = 0
    
    /// Initialize a new soundscape
    /// - Parameters:
    ///   - id: Unique identifier (defaults to a new UUID)
    ///   - name: The name of the soundscape
    ///   - description: A description of the soundscape
    ///   - type: The type of soundscape
    ///   - intensity: The intensity level
    ///   - audioFileName: The audio file name
    ///   - imageName: The image name
    ///   - isPremium: Whether this is a premium soundscape
    ///   - userRating: User rating (1-5)
    ///   - usageCount: The number of times used
    init(
        id: UUID = UUID(),
        name: String,
        description: String,
        type: SoundscapeType,
        intensity: SoundscapeIntensity,
        audioFileName: String,
        imageName: String,
        isPremium: Bool = false,
        userRating: Int? = nil,
        usageCount: Int = 0
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.type = type
        self.intensity = intensity
        self.audioFileName = audioFileName
        self.imageName = imageName
        self.isPremium = isPremium
        self.userRating = userRating
        self.usageCount = usageCount
    }
    
    /// Increment the usage count for this soundscape
    mutating func incrementUsage() {
        usageCount += 1
    }
    
    /// Set the user rating for this soundscape
    /// - Parameter rating: The rating (1-5)
    mutating func setRating(_ rating: Int) {
        guard (1...5).contains(rating) else { return }
        userRating = rating
    }
    
    /// Get the color associated with this soundscape type
    var color: Color {
        type.color
    }
    
    /// Get the icon name associated with this soundscape type
    var iconName: String {
        type.iconName
    }
    
    /// Check if two soundscapes are equal
    static func == (lhs: Soundscape, rhs: Soundscape) -> Bool {
        return lhs.id == rhs.id
    }
}

/// Types of soundscapes available in the app
enum SoundscapeType: String, Codable, CaseIterable {
    case whitePink = "White/Pink Noise"
    case brown = "Brown Noise"
    case ambient = "Ambient"
    case nature = "Nature"
    case active = "Active Cancellation"
    case custom = "Custom"
    
    /// Get the color associated with this soundscape type
    var color: Color {
        switch self {
        case .whitePink:
            return Color.blue
        case .brown:
            return Color.brown
        case .ambient:
            return Color.purple
        case .nature:
            return Color.green
        case .active:
            return Color.orange
        case .custom:
            return Color.gray
        }
    }
    
    /// Get the icon name associated with this soundscape type
    var iconName: String {
        switch self {
        case .whitePink:
            return "waveform"
        case .brown:
            return "waveform.path"
        case .ambient:
            return "speaker.wave.2"
        case .nature:
            return "leaf"
        case .active:
            return "ear"
        case .custom:
            return "slider.horizontal.3"
        }
    }
    
    /// Get a description of this soundscape type
    var description: String {
        switch self {
        case .whitePink:
            return "Consistent broadband noise that masks a wide range of distractions"
        case .brown:
            return "Low-frequency focused noise that's especially effective for deep concentration"
        case .ambient:
            return "Subtle environmental sounds that create a peaceful atmosphere"
        case .nature:
            return "Calming natural sounds like rainfall, ocean waves, or forest ambience"
        case .active:
            return "Adaptive noise cancellation that specifically targets your environment"
        case .custom:
            return "Personalized soundscape with your preferred settings"
        }
    }
}

/// Intensity levels for soundscapes
enum SoundscapeIntensity: String, Codable, CaseIterable {
    case gentle = "Gentle"
    case moderate = "Moderate"
    case strong = "Strong"
    
    /// Get a description of this intensity level
    var description: String {
        switch self {
        case .gentle:
            return "Subtle background presence that won't distract"
        case .moderate:
            return "Balanced sound level for everyday focus"
        case .strong:
            return "Powerful masking for noisy environments"
        }
    }
}

