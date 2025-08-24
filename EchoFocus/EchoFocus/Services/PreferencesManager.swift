import Foundation
import SwiftUI

/// Manages user preferences for the app
class PreferencesManager {
    // MARK: - Private Properties
    
    /// The key for storing user preferences
    private let preferencesKey = "com.echofocus.userPreferences"
    
    // MARK: - Public Methods
    
    /// Load user preferences from storage
    /// - Returns: User preferences
    func loadPreferences() -> UserPreferences {
        guard let data = UserDefaults.standard.data(forKey: preferencesKey),
              let preferences = try? JSONDecoder().decode(UserPreferences.self, from: data) else {
            return UserPreferences() // Return default preferences if none are saved
        }
        
        return preferences
    }
    
    /// Save user preferences to storage
    /// - Parameter preferences: The preferences to save
    func savePreferences(_ preferences: UserPreferences) {
        if let data = try? JSONEncoder().encode(preferences) {
            UserDefaults.standard.set(data, forKey: preferencesKey)
        }
    }
    
    /// Apply theme settings to the app
    /// - Parameter preferences: The user preferences
    func applyThemeSettings(from preferences: UserPreferences) {
        // In a real app, this would apply theme settings to the app
        // For now, we'll just print the settings
        
        print("Applying theme settings:")
        print("Theme: \(preferences.theme.rawValue)")
        print("Dark Mode: \(preferences.useDarkMode == true ? "Enabled" : preferences.useDarkMode == false ? "Disabled" : "System")")
        print("Accent Color: \(preferences.accentColor.rawValue)")
    }
    
    /// Reset preferences to defaults
    func resetToDefaults() {
        let defaults = UserPreferences()
        savePreferences(defaults)
    }
    
    /// Get the current color scheme based on preferences
    /// - Parameter preferences: The user preferences
    /// - Returns: The color scheme to use
    func getColorScheme(from preferences: UserPreferences) -> ColorScheme? {
        guard let useDarkMode = preferences.useDarkMode else {
            return nil // Use system setting
        }
        
        return useDarkMode ? .dark : .light
    }
    
    /// Get the accent color based on preferences
    /// - Parameter preferences: The user preferences
    /// - Returns: The accent color to use
    func getAccentColor(from preferences: UserPreferences) -> Color {
        return preferences.accentColor.color
    }
    
    /// Check if notifications are enabled
    /// - Parameter preferences: The user preferences
    /// - Returns: Whether notifications are enabled
    func areNotificationsEnabled(in preferences: UserPreferences) -> Bool {
        return preferences.enableNotifications
    }
    
    /// Check if session completion notifications are enabled
    /// - Parameter preferences: The user preferences
    /// - Returns: Whether session completion notifications are enabled
    func isSessionCompletionNotificationEnabled(in preferences: UserPreferences) -> Bool {
        return preferences.enableNotifications && preferences.notifyOnSessionComplete
    }
    
    /// Check if session reminder notifications are enabled
    /// - Parameter preferences: The user preferences
    /// - Returns: Whether session reminder notifications are enabled
    func isSessionReminderNotificationEnabled(in preferences: UserPreferences) -> Bool {
        return preferences.enableNotifications && preferences.notifySessionReminders
    }
    
    /// Get the audio quality settings
    /// - Parameter preferences: The user preferences
    /// - Returns: The audio quality settings
    func getAudioQualitySettings(from preferences: UserPreferences) -> (sampleRate: Double, fftSize: Int) {
        let quality = preferences.audioQuality
        return (sampleRate: quality.sampleRate, fftSize: quality.fftSize)
    }
    
    /// Check if haptic feedback is enabled
    /// - Parameter preferences: The user preferences
    /// - Returns: Whether haptic feedback is enabled
    func isHapticFeedbackEnabled(in preferences: UserPreferences) -> Bool {
        return preferences.enableHaptics
    }
    
    /// Get the default session duration in minutes
    /// - Parameter preferences: The user preferences
    /// - Returns: The default session duration
    func getDefaultSessionDuration(from preferences: UserPreferences) -> Int {
        return preferences.defaultSessionDuration
    }
    
    /// Check if environment analysis should be shown during sessions
    /// - Parameter preferences: The user preferences
    /// - Returns: Whether to show environment analysis during sessions
    func shouldShowEnvironmentDuringSession(in preferences: UserPreferences) -> Bool {
        return preferences.showEnvironmentDuringSession
    }
    
    /// Check if soundscapes should be automatically suggested
    /// - Parameter preferences: The user preferences
    /// - Returns: Whether to automatically suggest soundscapes
    func shouldAutoSuggestSoundscapes(in preferences: UserPreferences) -> Bool {
        return preferences.autoSuggestSoundscapes
    }
    
    /// Check if environment should be analyzed on app launch
    /// - Parameter preferences: The user preferences
    /// - Returns: Whether to analyze environment on app launch
    func shouldAnalyzeEnvironmentOnLaunch(in preferences: UserPreferences) -> Bool {
        return preferences.analyzeEnvironmentOnLaunch
    }
}

