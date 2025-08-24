import Foundation
import SwiftUI

/// Represents user preferences for the app
struct UserPreferences: Codable {
    /// The preferred app theme
    var theme: AppTheme = .system
    
    /// Whether to use dark mode
    var useDarkMode: Bool?
    
    /// The preferred accent color
    var accentColor: AppAccentColor = .blue
    
    /// Audio quality settings
    var audioQuality: AudioQuality = .high
    
    /// Whether to enable haptic feedback
    var enableHaptics: Bool = true
    
    /// Whether to show environment analysis during sessions
    var showEnvironmentDuringSession: Bool = true
    
    /// Whether to enable notifications
    var enableNotifications: Bool = true
    
    /// Whether to show session completion notification
    var notifyOnSessionComplete: Bool = true
    
    /// Whether to show session reminder notifications
    var notifySessionReminders: Bool = true
    
    /// Whether to enable background audio processing
    var enableBackgroundAudio: Bool = true
    
    /// Default session duration in minutes
    var defaultSessionDuration: Int = 25
    
    /// Whether to automatically suggest soundscapes
    var autoSuggestSoundscapes: Bool = true
    
    /// Whether to automatically analyze the environment on app launch
    var analyzeEnvironmentOnLaunch: Bool = true
    
    /// Initialize with default values
    init() {}
    
    /// Initialize with custom values
    /// - Parameters:
    ///   - theme: The preferred app theme
    ///   - useDarkMode: Whether to use dark mode
    ///   - accentColor: The preferred accent color
    ///   - audioQuality: Audio quality settings
    ///   - enableHaptics: Whether to enable haptic feedback
    ///   - showEnvironmentDuringSession: Whether to show environment analysis during sessions
    ///   - enableNotifications: Whether to enable notifications
    ///   - notifyOnSessionComplete: Whether to show session completion notification
    ///   - notifySessionReminders: Whether to show session reminder notifications
    ///   - enableBackgroundAudio: Whether to enable background audio processing
    ///   - defaultSessionDuration: Default session duration in minutes
    ///   - autoSuggestSoundscapes: Whether to automatically suggest soundscapes
    ///   - analyzeEnvironmentOnLaunch: Whether to automatically analyze the environment on app launch
    init(
        theme: AppTheme = .system,
        useDarkMode: Bool? = nil,
        accentColor: AppAccentColor = .blue,
        audioQuality: AudioQuality = .high,
        enableHaptics: Bool = true,
        showEnvironmentDuringSession: Bool = true,
        enableNotifications: Bool = true,
        notifyOnSessionComplete: Bool = true,
        notifySessionReminders: Bool = true,
        enableBackgroundAudio: Bool = true,
        defaultSessionDuration: Int = 25,
        autoSuggestSoundscapes: Bool = true,
        analyzeEnvironmentOnLaunch: Bool = true
    ) {
        self.theme = theme
        self.useDarkMode = useDarkMode
        self.accentColor = accentColor
        self.audioQuality = audioQuality
        self.enableHaptics = enableHaptics
        self.showEnvironmentDuringSession = showEnvironmentDuringSession
        self.enableNotifications = enableNotifications
        self.notifyOnSessionComplete = notifyOnSessionComplete
        self.notifySessionReminders = notifySessionReminders
        self.enableBackgroundAudio = enableBackgroundAudio
        self.defaultSessionDuration = defaultSessionDuration
        self.autoSuggestSoundscapes = autoSuggestSoundscapes
        self.analyzeEnvironmentOnLaunch = analyzeEnvironmentOnLaunch
    }
}

/// App theme options
enum AppTheme: String, Codable, CaseIterable {
    case light = "Light"
    case dark = "Dark"
    case system = "System"
    
    /// Get the display name for this theme
    var displayName: String {
        rawValue
    }
    
    /// Get the icon name for this theme
    var iconName: String {
        switch self {
        case .light:
            return "sun.max"
        case .dark:
            return "moon"
        case .system:
            return "gear"
        }
    }
}

/// App accent color options
enum AppAccentColor: String, Codable, CaseIterable {
    case blue = "Blue"
    case purple = "Purple"
    case pink = "Pink"
    case red = "Red"
    case orange = "Orange"
    case yellow = "Yellow"
    case green = "Green"
    case teal = "Teal"
    
    /// Get the display name for this color
    var displayName: String {
        rawValue
    }
    
    /// Get the actual color value
    var color: Color {
        switch self {
        case .blue:
            return .blue
        case .purple:
            return .purple
        case .pink:
            return .pink
        case .red:
            return .red
        case .orange:
            return .orange
        case .yellow:
            return .yellow
        case .green:
            return .green
        case .teal:
            return .teal
        }
    }
}

/// Audio quality options
enum AudioQuality: String, Codable, CaseIterable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    
    /// Get the display name for this quality level
    var displayName: String {
        rawValue
    }
    
    /// Get a description of this quality level
    var description: String {
        switch self {
        case .low:
            return "Lower CPU usage, reduced battery consumption"
        case .medium:
            return "Balanced quality and performance"
        case .high:
            return "Best audio quality, higher CPU usage"
        }
    }
    
    /// Get the sample rate for this quality level
    var sampleRate: Double {
        switch self {
        case .low:
            return 22050
        case .medium:
            return 44100
        case .high:
            return 48000
        }
    }
    
    /// Get the FFT size for this quality level
    var fftSize: Int {
        switch self {
        case .low:
            return 1024
        case .medium:
            return 2048
        case .high:
            return 4096
        }
    }
}

