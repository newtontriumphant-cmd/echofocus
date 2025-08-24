import SwiftUI

/// The main dashboard view for the app
struct DashboardView: View {
    // MARK: - Properties
    
    /// The app state
    @EnvironmentObject var appState: AppState
    
    /// Whether the session setup sheet is presented
    @State private var isSessionSetupPresented = false
    
    /// The selected session duration in minutes
    @State private var selectedDuration = 25
    
    /// The selected soundscape
    @State private var selectedSoundscape: Soundscape?
    
    /// Whether the environment analysis is in progress
    @State private var isAnalyzing = false
    
    /// Available durations in minutes
    private let availableDurations = [15, 25, 30, 45, 60, 90]
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Welcome section
                    welcomeSection
                    
                    // Environment analysis card
                    environmentAnalysisCard
                    
                    // Quick start section
                    quickStartSection
                    
                    // Recent sessions section
                    recentSessionsSection
                    
                    // Favorite soundscapes section
                    favoriteSoundscapesSection
                }
                .padding()
            }
            .navigationTitle("EchoFocus")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        toggleEnvironmentAnalysis()
                    }) {
                        Image(systemName: isAnalyzing ? "mic.slash" : "mic")
                    }
                }
            }
            .sheet(isPresented: $isSessionSetupPresented) {
                sessionSetupSheet
            }
            .onAppear {
                isAnalyzing = appState.isAnalyzingEnvironment
                
                // Set default soundscape if none selected
                if selectedSoundscape == nil && !appState.availableSoundscapes.isEmpty {
                    selectedSoundscape = appState.availableSoundscapes.first
                }
                
                // Set default duration from preferences
                selectedDuration = appState.preferences.defaultSessionDuration
            }
        }
    }
    
    // MARK: - View Components
    
    /// Welcome section
    private var welcomeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Welcome to EchoFocus")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Create your perfect focus environment")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 10)
    }
    
    /// Environment analysis card
    private var environmentAnalysisCard: some View {
        EnvironmentAnalysisCard(
            environment: appState.currentEnvironment,
            isAnalyzing: $isAnalyzing
        )
        .frame(height: 200)
        .onTapGesture {
            toggleEnvironmentAnalysis()
        }
    }
    
    /// Quick start section
    private var quickStartSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Quick Start")
                .font(.headline)
            
            // Start focus session button
            Button(action: {
                isSessionSetupPresented = true
            }) {
                HStack {
                    Image(systemName: "play.circle.fill")
                        .font(.title2)
                    
                    Text("Start Focus Session")
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.accentColor.opacity(0.1))
                )
            }
            .buttonStyle(PlainButtonStyle())
            
            // Recommended soundscape based on environment
            if let environment = appState.currentEnvironment,
               let recommendedSoundscape = getRecommendedSoundscape(for: environment) {
                
                Button(action: {
                    selectedSoundscape = recommendedSoundscape
                    isSessionSetupPresented = true
                }) {
                    HStack {
                        Image(systemName: "wand.and.stars")
                            .font(.title2)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Recommended for Your Environment")
                                .fontWeight(.semibold)
                            
                            Text(recommendedSoundscape.name)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(recommendedSoundscape.color.opacity(0.1))
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    /// Recent sessions section
    private var recentSessionsSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Recent Sessions")
                .font(.headline)
            
            if appState.sessionHistory.isEmpty {
                Text("No recent sessions")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                // Show the last 3 sessions
                ForEach(Array(appState.sessionHistory.prefix(3))) { session in
                    RecentSessionCard(session: session)
                }
                
                // View all button
                Button(action: {
                    appState.currentScreen = .statistics
                }) {
                    Text("View All Sessions")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
    }
    
    /// Favorite soundscapes section
    private var favoriteSoundscapesSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Favorite Soundscapes")
                .font(.headline)
            
            if appState.favoriteSoundscapes.isEmpty {
                Text("No favorite soundscapes")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                // Show favorites in a horizontal scroll
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 15) {
                        ForEach(appState.favoriteSoundscapes) { soundscape in
                            FavoriteSoundscapeCard(soundscape: soundscape)
                                .onTapGesture {
                                    selectedSoundscape = soundscape
                                    isSessionSetupPresented = true
                                }
                        }
                    }
                    .padding(.horizontal, 1)
                }
                .frame(height: 150)
            }
            
            // Browse all button
            Button(action: {
                appState.currentScreen = .soundscapeLibrary
            }) {
                Text("Browse All Soundscapes")
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
    }
    
    /// Session setup sheet
    private var sessionSetupSheet: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Duration selection
                VStack(alignment: .leading, spacing: 10) {
                    Text("Session Duration")
                        .font(.headline)
                    
                    Picker("Duration", selection: $selectedDuration) {
                        ForEach(availableDurations, id: \.self) { duration in
                            Text("\(duration) min").tag(duration)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                .padding(.horizontal)
                
                // Soundscape selection
                VStack(alignment: .leading, spacing: 10) {
                    Text("Soundscape")
                        .font(.headline)
                    
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))], spacing: 15) {
                            ForEach(appState.availableSoundscapes) { soundscape in
                                SoundscapeSelectionCard(
                                    soundscape: soundscape,
                                    isSelected: selectedSoundscape?.id == soundscape.id
                                )
                                .onTapGesture {
                                    selectedSoundscape = soundscape
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Start button
                Button(action: {
                    startFocusSession()
                }) {
                    Text("Start Session")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.accentColor)
                        )
                }
                .padding(.horizontal)
                .disabled(selectedSoundscape == nil)
                .opacity(selectedSoundscape == nil ? 0.5 : 1)
            }
            .navigationTitle("Session Setup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        isSessionSetupPresented = false
                    }
                }
            }
        }
    }
    
    // MARK: - Helper Components
    
    /// Card for a recent session
    struct RecentSessionCard: View {
        let session: FocusSession
        
        var body: some View {
            HStack {
                // Soundscape icon
                Image(systemName: session.soundscape.iconName)
                    .font(.title2)
                    .foregroundColor(session.soundscape.color)
                    .frame(width: 40, height: 40)
                    .background(
                        Circle()
                            .fill(session.soundscape.color.opacity(0.1))
                    )
                
                // Session details
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.soundscape.name)
                        .fontWeight(.medium)
                    
                    Text(formatDuration(session.actualDuration))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Date
                Text(formatDate(session.startTime))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.secondarySystemBackground))
            )
        }
        
        /// Format a duration in seconds to a readable string
        /// - Parameter duration: The duration in seconds
        /// - Returns: Formatted duration string
        private func formatDuration(_ duration: TimeInterval) -> String {
            let minutes = Int(duration / 60)
            return "\(minutes) min"
        }
        
        /// Format a date to a readable string
        /// - Parameter date: The date
        /// - Returns: Formatted date string
        private func formatDate(_ date: Date) -> String {
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            formatter.timeStyle = .short
            return formatter.string(from: date)
        }
    }
    
    /// Card for a favorite soundscape
    struct FavoriteSoundscapeCard: View {
        let soundscape: Soundscape
        
        var body: some View {
            VStack(alignment: .leading, spacing: 10) {
                // Icon
                Image(systemName: soundscape.iconName)
                    .font(.title)
                    .foregroundColor(soundscape.color)
                    .frame(width: 50, height: 50)
                    .background(
                        Circle()
                            .fill(soundscape.color.opacity(0.1))
                    )
                
                // Name
                Text(soundscape.name)
                    .fontWeight(.medium)
                
                // Type
                Text(soundscape.type.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .frame(width: 130, height: 140)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.secondarySystemBackground))
            )
        }
    }
    
    /// Card for soundscape selection
    struct SoundscapeSelectionCard: View {
        let soundscape: Soundscape
        let isSelected: Bool
        
        var body: some View {
            VStack(alignment: .leading, spacing: 8) {
                // Icon
                Image(systemName: soundscape.iconName)
                    .font(.title3)
                    .foregroundColor(isSelected ? .white : soundscape.color)
                    .frame(width: 40, height: 40)
                    .background(
                        Circle()
                            .fill(isSelected ? soundscape.color : soundscape.color.opacity(0.1))
                    )
                
                // Name
                Text(soundscape.name)
                    .fontWeight(.medium)
                    .foregroundColor(isSelected ? .primary : .primary)
                
                // Type
                Text(soundscape.type.rawValue)
                    .font(.caption)
                    .foregroundColor(isSelected ? .primary.opacity(0.8) : .secondary)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? soundscape.color.opacity(0.2) : Color(.secondarySystemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? soundscape.color : Color.clear, lineWidth: 2)
                    )
            )
        }
    }
    
    // MARK: - Private Methods
    
    /// Toggle environment analysis
    private func toggleEnvironmentAnalysis() {
        isAnalyzing.toggle()
        
        if isAnalyzing {
            appState.startEnvironmentAnalysis()
        } else {
            appState.stopEnvironmentAnalysis()
        }
    }
    
    /// Start a focus session
    private func startFocusSession() {
        guard let soundscape = selectedSoundscape else { return }
        
        // Start the session
        appState.startSession(duration: selectedDuration, soundscape: soundscape)
        
        // Record usage of the soundscape
        appState.soundscapeManager.recordUsage(of: soundscape)
        
        // Switch to the focus session screen
        appState.currentScreen = .focusSession
        
        // Dismiss the sheet
        isSessionSetupPresented = false
    }
    
    /// Get a recommended soundscape for an environment
    /// - Parameter environment: The environment profile
    /// - Returns: A recommended soundscape
    private func getRecommendedSoundscape(for environment: EnvironmentProfile) -> Soundscape? {
        let recommendedSoundscapes = appState.soundscapeManager.getRecommendedSoundscapes(for: environment)
        return recommendedSoundscapes.first
    }
}

// MARK: - Environment Analysis Card

/// Card showing the current environment analysis
struct EnvironmentAnalysisCard: View {
    // MARK: - Properties
    
    /// The current environment profile
    let environment: EnvironmentProfile?
    
    /// Whether analysis is in progress
    @Binding var isAnalyzing: Bool
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            // Background
            RoundedRectangle(cornerRadius: 16)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.accentColor.opacity(0.7),
                            Color.accentColor.opacity(0.3)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Content
            if isAnalyzing && environment == nil {
                // Analyzing state
                VStack(spacing: 15) {
                    ProgressView()
                        .scaleEffect(1.5)
                    
                    Text("Analyzing your environment...")
                        .font(.headline)
                        .foregroundColor(.white)
                }
            } else if let environment = environment {
                // Environment data
                VStack(alignment: .leading, spacing: 15) {
                    // Header
                    HStack {
                        Text("Environment Analysis")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        // Noise level indicator
                        HStack(spacing: 5) {
                            Circle()
                                .fill(Color(environment.noiseLevel.color))
                                .frame(width: 10, height: 10)
                            
                            Text(environment.noiseLevel.rawValue)
                                .font(.subheadline)
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            Capsule()
                                .fill(Color.black.opacity(0.2))
                        )
                    }
                    
                    // Dominant noise types
                    if !environment.dominantNoiseTypes.isEmpty {
                        HStack {
                            Text("Detected:")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.8))
                            
                            ForEach(environment.dominantNoiseTypes, id: \.self) { noiseType in
                                HStack(spacing: 4) {
                                    Image(systemName: noiseType.iconName)
                                        .font(.caption)
                                    
                                    Text(noiseType.rawValue)
                                        .font(.caption)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(Color.white.opacity(0.2))
                                )
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Frequency visualization
                    HStack(alignment: .bottom, spacing: 2) {
                        ForEach(0..<min(30, environment.frequencySpectrum.allFrequencies.count), id: \.self) { index in
                            let value = environment.frequencySpectrum.allFrequencies[index]
                            
                            Rectangle()
                                .fill(Color.white.opacity(0.7))
                                .frame(width: 3, height: CGFloat(value * 50))
                        }
                    }
                    .frame(height: 50)
                    
                    // Tap to update
                    Text("Tap to update analysis")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .padding()
            } else {
                // No analysis yet
                VStack(spacing: 10) {
                    Image(systemName: "mic")
                        .font(.largeTitle)
                        .foregroundColor(.white)
                    
                    Text("Tap to analyze your environment")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text("EchoFocus will listen to your surroundings and recommend the best soundscape")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            }
        }
    }
}

// MARK: - Preview

struct DashboardView_Previews: PreviewProvider {
    static var previews: some View {
        DashboardView()
            .environmentObject(AppState())
    }
}

