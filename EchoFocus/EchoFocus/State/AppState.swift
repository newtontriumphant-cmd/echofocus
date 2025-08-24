import Foundation
import Combine
import SwiftUI

/// The main state container for the EchoFocus app
class AppState: ObservableObject {
    // MARK: - Published Properties
    
    /// The current active focus session, if any
    @Published var currentSession: FocusSession?
    
    /// The current environment profile based on analysis
    @Published var currentEnvironment: EnvironmentProfile?
    
    /// The list of available soundscapes
    @Published var availableSoundscapes: [Soundscape] = []
    
    /// The user's favorite soundscapes
    @Published var favoriteSoundscapes: [Soundscape] = []
    
    /// The user's focus session history
    @Published var sessionHistory: [FocusSession] = []
    
    /// The user's preferences
    @Published var preferences: UserPreferences = UserPreferences()
    
    /// The current app screen/tab
    @Published var currentScreen: AppScreen = .dashboard
    
    /// Whether a focus session is currently active
    @Published var isSessionActive: Bool = false
    
    /// Whether the app is currently analyzing the environment
    @Published var isAnalyzingEnvironment: Bool = false
    
    // MARK: - Services
    
    /// The audio manager for handling all audio processing
    let audioManager = AudioManager()
    
    /// The soundscape manager for handling soundscape operations
    let soundscapeManager = SoundscapeManager()
    
    /// The statistics manager for tracking and analyzing focus data
    let statisticsManager = StatisticsManager()
    
    /// The preferences manager for handling user preferences
    let preferencesManager = PreferencesManager()
    
    // MARK: - Private Properties
    
    /// Cancellables for managing Combine subscriptions
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init() {
        setupBindings()
        loadInitialData()
    }
    
    // MARK: - Setup Methods
    
    /// Set up Combine bindings between components
    private func setupBindings() {
        // Bind audio manager's environment analysis to current environment
        audioManager.$environmentAnalysis
            .compactMap { $0 }
            .map { EnvironmentProfile(from: $0) }
            .assign(to: &$currentEnvironment)
        
        // Bind session state changes
        $currentSession
            .map { $0 != nil }
            .assign(to: &$isSessionActive)
    }
    
    /// Load initial app data
    private func loadInitialData() {
        // Load soundscapes
        availableSoundscapes = soundscapeManager.loadSoundscapes()
        favoriteSoundscapes = soundscapeManager.loadFavoriteSoundscapes()
        
        // Load session history
        sessionHistory = statisticsManager.loadSessionHistory()
        
        // Load user preferences
        preferences = preferencesManager.loadPreferences()
    }
    
    // MARK: - Session Management
    
    /// Start a new focus session
    /// - Parameter duration: The duration of the session in minutes
    func startSession(duration: Int, soundscape: Soundscape) {
        let session = FocusSession(
            startTime: Date(),
            duration: TimeInterval(duration * 60),
            environment: currentEnvironment,
            soundscape: soundscape
        )
        
        currentSession = session
        audioManager.startAudioProcessing(with: soundscape)
    }
    
    /// End the current focus session
    func endSession() {
        guard var session = currentSession else { return }
        
        session.endTime = Date()
        statisticsManager.saveSession(session)
        sessionHistory.append(session)
        
        currentSession = nil
        audioManager.stopAudioProcessing()
    }
    
    /// Pause the current focus session
    func pauseSession() {
        guard currentSession != nil else { return }
        
        audioManager.pauseAudioProcessing()
    }
    
    /// Resume the current focus session
    func resumeSession() {
        guard currentSession != nil else { return }
        
        audioManager.resumeAudioProcessing()
    }
    
    // MARK: - Environment Analysis
    
    /// Start analyzing the environment
    func startEnvironmentAnalysis() {
        isAnalyzingEnvironment = true
        audioManager.startEnvironmentAnalysis()
    }
    
    /// Stop analyzing the environment
    func stopEnvironmentAnalysis() {
        isAnalyzingEnvironment = false
        audioManager.stopEnvironmentAnalysis()
    }
    
    // MARK: - Soundscape Management
    
    /// Add a soundscape to favorites
    /// - Parameter soundscape: The soundscape to add to favorites
    func addToFavorites(_ soundscape: Soundscape) {
        if !favoriteSoundscapes.contains(where: { $0.id == soundscape.id }) {
            favoriteSoundscapes.append(soundscape)
            soundscapeManager.saveFavoriteSoundscapes(favoriteSoundscapes)
        }
    }
    
    /// Remove a soundscape from favorites
    /// - Parameter soundscape: The soundscape to remove from favorites
    func removeFromFavorites(_ soundscape: Soundscape) {
        favoriteSoundscapes.removeAll(where: { $0.id == soundscape.id })
        soundscapeManager.saveFavoriteSoundscapes(favoriteSoundscapes)
    }
    
    // MARK: - Preferences Management
    
    /// Save the current user preferences
    func savePreferences() {
        preferencesManager.savePreferences(preferences)
    }
}

/// The main screens of the app
enum AppScreen {
    case dashboard
    case focusSession
    case soundscapeLibrary
    case statistics
    case settings
}

