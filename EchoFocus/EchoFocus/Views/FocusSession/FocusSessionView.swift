import SwiftUI

/// The focus session view for the app
struct FocusSessionView: View {
    // MARK: - Properties
    
    /// The app state
    @EnvironmentObject var appState: AppState
    
    /// Whether the session is paused
    @State private var isPaused = false
    
    /// Whether the end session confirmation is presented
    @State private var isEndSessionConfirmationPresented = false
    
    /// Whether the session completed alert is presented
    @State private var isSessionCompletedAlertPresented = false
    
    /// Whether the session rating sheet is presented
    @State private var isRatingSheetPresented = false
    
    /// The selected rating (1-5)
    @State private var selectedRating: Int?
    
    /// Session notes
    @State private var sessionNotes = ""
    
    /// Timer for updating the session
    @State private var timer: Timer?
    
    /// The remaining time in seconds
    @State private var remainingTime: TimeInterval = 0
    
    /// The elapsed time in seconds
    @State private var elapsedTime: TimeInterval = 0
    
    /// The current session progress (0-1)
    @State private var progress: Double = 0
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Session info
                sessionInfoSection
                
                // Audio visualization
                audioVisualizationSection
                
                // Timer display
                timerSection
                
                // Controls
                controlsSection
                
                Spacer()
                
                // Environment info (if enabled)
                if appState.preferences.showEnvironmentDuringSession {
                    environmentInfoSection
                }
            }
            .padding()
            .navigationTitle("Focus Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        isEndSessionConfirmationPresented = true
                    }) {
                        Image(systemName: "xmark.circle")
                    }
                }
            }
            .onAppear {
                startSessionTimer()
            }
            .onDisappear {
                stopSessionTimer()
            }
            .alert(isPresented: $isEndSessionConfirmationPresented) {
                Alert(
                    title: Text("End Session?"),
                    message: Text("Are you sure you want to end your current focus session?"),
                    primaryButton: .destructive(Text("End Session")) {
                        endSession()
                    },
                    secondaryButton: .cancel()
                )
            }
            .alert(isPresented: $isSessionCompletedAlertPresented) {
                Alert(
                    title: Text("Session Completed!"),
                    message: Text("Your focus session has been completed successfully."),
                    dismissButton: .default(Text("Rate Session")) {
                        isRatingSheetPresented = true
                    }
                )
            }
            .sheet(isPresented: $isRatingSheetPresented) {
                sessionRatingSheet
            }
        }
    }
    
    // MARK: - View Components
    
    /// Session info section
    private var sessionInfoSection: some View {
        VStack(spacing: 10) {
            // Session name
            if let session = appState.currentSession {
                Text(session.soundscape.name)
                    .font(.title2)
                    .fontWeight(.bold)
                
                // Session type
                Text(session.soundscape.type.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
    }
    
    /// Audio visualization section
    private var audioVisualizationSection: some View {
        AudioVisualization(
            inputLevels: appState.audioManager.audioLevels,
            outputLevels: appState.audioManager.counterSoundLevels,
            isPaused: isPaused
        )
        .frame(height: 200)
        .padding(.vertical)
    }
    
    /// Timer section
    private var timerSection: some View {
        VStack(spacing: 15) {
            // Progress ring
            ZStack {
                // Background ring
                Circle()
                    .stroke(
                        Color.accentColor.opacity(0.2),
                        lineWidth: 15
                    )
                
                // Progress ring
                Circle()
                    .trim(from: 0, to: CGFloat(progress))
                    .stroke(
                        Color.accentColor,
                        style: StrokeStyle(
                            lineWidth: 15,
                            lineCap: .round
                        )
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.linear, value: progress)
                
                // Time display
                VStack(spacing: 5) {
                    Text(formatTime(remainingTime))
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                    
                    Text("remaining")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 200, height: 200)
            
            // Elapsed time
            Text("Elapsed: \(formatTime(elapsedTime))")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
    
    /// Controls section
    private var controlsSection: some View {
        HStack(spacing: 30) {
            // Pause/Resume button
            Button(action: {
                togglePause()
            }) {
                Image(systemName: isPaused ? "play.circle.fill" : "pause.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.accentColor)
            }
            .buttonStyle(PlainButtonStyle())
            
            // End session button
            Button(action: {
                isEndSessionConfirmationPresented = true
            }) {
                Image(systemName: "stop.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.red)
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    /// Environment info section
    private var environmentInfoSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Environment")
                .font(.headline)
            
            if let environment = appState.currentSession?.environment {
                HStack {
                    // Noise level
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Noise Level")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Circle()
                                .fill(Color(environment.noiseLevel.color))
                                .frame(width: 10, height: 10)
                            
                            Text(environment.noiseLevel.rawValue)
                                .font(.subheadline)
                        }
                    }
                    
                    Spacer()
                    
                    // Dominant noise type
                    if let dominantType = environment.dominantNoiseTypes.first {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Dominant Noise")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            HStack {
                                Image(systemName: dominantType.iconName)
                                    .font(.caption)
                                
                                Text(dominantType.rawValue)
                                    .font(.subheadline)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Frequency range
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Frequency Range")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(environment.frequencySpectrum.dominantRange.rawValue)
                            .font(.subheadline)
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.secondarySystemBackground))
                )
            } else {
                Text("No environment data available")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            }
        }
    }
    
    /// Session rating sheet
    private var sessionRatingSheet: some View {
        NavigationView {
            VStack(spacing: 30) {
                // Rating prompt
                Text("How was your focus session?")
                    .font(.title2)
                    .fontWeight(.bold)
                
                // Star rating
                HStack(spacing: 15) {
                    ForEach(1...5, id: \.self) { rating in
                        Button(action: {
                            selectedRating = rating
                        }) {
                            Image(systemName: rating <= (selectedRating ?? 0) ? "star.fill" : "star")
                                .font(.system(size: 40))
                                .foregroundColor(rating <= (selectedRating ?? 0) ? .yellow : .gray)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                
                // Notes field
                VStack(alignment: .leading, spacing: 10) {
                    Text("Session Notes (Optional)")
                        .font(.headline)
                    
                    TextEditor(text: $sessionNotes)
                        .frame(height: 150)
                        .padding(4)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
                        )
                }
                
                Spacer()
                
                // Submit button
                Button(action: {
                    saveSessionRating()
                }) {
                    Text("Save Rating")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.accentColor)
                        )
                }
                .disabled(selectedRating == nil)
                .opacity(selectedRating == nil ? 0.5 : 1)
            }
            .padding()
            .navigationTitle("Session Feedback")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Skip") {
                        isRatingSheetPresented = false
                        navigateToDashboard()
                    }
                }
            }
        }
    }
    
    // MARK: - Private Methods
    
    /// Start the session timer
    private func startSessionTimer() {
        guard let session = appState.currentSession else { return }
        
        // Calculate initial values
        let startTime = session.startTime
        let duration = session.duration
        
        updateTimerValues(startTime: startTime, duration: duration)
        
        // Create timer
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            updateTimerValues(startTime: startTime, duration: duration)
            
            // Check if session is complete
            if remainingTime <= 0 {
                completeSession()
            }
        }
    }
    
    /// Stop the session timer
    private func stopSessionTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    /// Update timer values
    /// - Parameters:
    ///   - startTime: The session start time
    ///   - duration: The session duration
    private func updateTimerValues(startTime: Date, duration: TimeInterval) {
        let now = Date()
        elapsedTime = now.timeIntervalSince(startTime)
        remainingTime = max(0, duration - elapsedTime)
        progress = min(1.0, elapsedTime / duration)
    }
    
    /// Format time in seconds to a readable string
    /// - Parameter timeInterval: The time in seconds
    /// - Returns: Formatted time string (MM:SS)
    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    /// Toggle pause state
    private func togglePause() {
        isPaused.toggle()
        
        if isPaused {
            appState.pauseSession()
        } else {
            appState.resumeSession()
        }
    }
    
    /// End the current session
    private func endSession() {
        stopSessionTimer()
        appState.endSession()
        navigateToDashboard()
    }
    
    /// Complete the current session
    private func completeSession() {
        stopSessionTimer()
        appState.endSession()
        isSessionCompletedAlertPresented = true
    }
    
    /// Save the session rating
    private func saveSessionRating() {
        guard let rating = selectedRating else { return }
        
        // Update the last session with rating and notes
        var sessions = appState.sessionHistory
        if var lastSession = sessions.last {
            lastSession.userRating = rating
            lastSession.notes = sessionNotes.isEmpty ? nil : sessionNotes
            
            // Replace the last session with the updated one
            if !sessions.isEmpty {
                sessions[sessions.count - 1] = lastSession
                appState.statisticsManager.saveSession(lastSession)
            }
        }
        
        isRatingSheetPresented = false
        navigateToDashboard()
    }
    
    /// Navigate to the dashboard
    private func navigateToDashboard() {
        appState.currentScreen = .dashboard
    }
}

// MARK: - Audio Visualization

/// Audio visualization component
struct AudioVisualization: View {
    // MARK: - Properties
    
    /// The input audio levels
    let inputLevels: [Float]
    
    /// The output audio levels
    let outputLevels: [Float]
    
    /// Whether the visualization is paused
    let isPaused: Bool
    
    /// Animation state for wave effect
    @State private var animationOffset: CGFloat = 0
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            // Background
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
            
            VStack {
                // Title
                Text("Audio Visualization")
                    .font(.headline)
                    .padding(.top)
                
                Spacer()
                
                // Input wave
                waveView(
                    levels: inputLevels,
                    color: Color.blue,
                    title: "Environment"
                )
                
                // Output wave
                waveView(
                    levels: outputLevels,
                    color: Color.green,
                    title: "Counter-Sound"
                )
                
                Spacer()
                
                // Paused indicator
                if isPaused {
                    Text("Paused")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.bottom, 5)
                }
            }
        }
        .onAppear {
            // Start animation if not paused
            if !isPaused {
                startAnimation()
            }
        }
        .onChange(of: isPaused) { newValue in
            if newValue {
                // Stop animation
                withAnimation(.linear(duration: 0.2)) {
                    animationOffset = 0
                }
            } else {
                // Resume animation
                startAnimation()
            }
        }
    }
    
    /// Create a wave visualization
    /// - Parameters:
    ///   - levels: The audio levels
    ///   - color: The wave color
    ///   - title: The wave title
    /// - Returns: Wave visualization view
    private func waveView(levels: [Float], color: Color, title: String) -> some View {
        VStack(spacing: 5) {
            // Wave
            ZStack {
                // Wave path
                wavePath(levels: levels, color: color)
                    .offset(x: animationOffset, y: 0)
                
                // Mirror wave path (for continuous effect)
                wavePath(levels: levels, color: color)
                    .offset(x: animationOffset + UIScreen.main.bounds.width, y: 0)
            }
            .frame(height: 60)
            .clipped()
            
            // Title
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    /// Create a wave path
    /// - Parameters:
    ///   - levels: The audio levels
    ///   - color: The wave color
    /// - Returns: Wave path view
    private func wavePath(levels: [Float], color: Color) -> some View {
        GeometryReader { geometry in
            Path { path in
                let width = geometry.size.width
                let height = geometry.size.height
                let midHeight = height / 2
                
                // Start at the left edge
                path.move(to: CGPoint(x: 0, y: midHeight))
                
                // Draw the wave
                for (index, level) in levels.enumerated() {
                    let x = width * CGFloat(index) / CGFloat(levels.count - 1)
                    let y = midHeight - CGFloat(level) * midHeight
                    
                    if index == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
                
                // Complete the path back to the bottom
                path.addLine(to: CGPoint(x: width, y: midHeight))
                path.addLine(to: CGPoint(x: 0, y: midHeight))
            }
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [color.opacity(0.7), color.opacity(0.3)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
    }
    
    /// Start the wave animation
    private func startAnimation() {
        withAnimation(
            Animation.linear(duration: 20)
                .repeatForever(autoreverses: false)
        ) {
            animationOffset = -UIScreen.main.bounds.width
        }
    }
}

// MARK: - Preview

struct FocusSessionView_Previews: PreviewProvider {
    static var previews: some View {
        FocusSessionView()
            .environmentObject(AppState())
    }
}

