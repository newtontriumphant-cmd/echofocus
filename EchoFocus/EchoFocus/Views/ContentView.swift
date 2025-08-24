import SwiftUI

/// The main content view for the app
struct ContentView: View {
    // MARK: - Properties
    
    /// The app state
    @EnvironmentObject var appState: AppState
    
    /// The color scheme
    @Environment(\.colorScheme) var colorScheme
    
    // MARK: - Body
    
    var body: some View {
        TabView(selection: $appState.currentScreen) {
            // Dashboard Tab
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "house")
                }
                .tag(AppScreen.dashboard)
            
            // Focus Session Tab (only shown when a session is active)
            if appState.isSessionActive {
                FocusSessionView()
                    .tabItem {
                        Label("Focus", systemImage: "brain")
                    }
                    .tag(AppScreen.focusSession)
            }
            
            // Soundscape Library Tab
            SoundscapeLibraryView()
                .tabItem {
                    Label("Soundscapes", systemImage: "waveform")
                }
                .tag(AppScreen.soundscapeLibrary)
            
            // Statistics Tab
            StatisticsView()
                .tabItem {
                    Label("Statistics", systemImage: "chart.bar")
                }
                .tag(AppScreen.statistics)
            
            // Settings Tab
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(AppScreen.settings)
        }
        .accentColor(appState.preferences.accentColor.color)
        .preferredColorScheme(getPreferredColorScheme())
        .onAppear {
            setupAppearance()
            checkForEnvironmentAnalysis()
        }
    }
    
    // MARK: - Private Methods
    
    /// Set up the app appearance
    private func setupAppearance() {
        // Apply theme settings
        let preferencesManager = PreferencesManager()
        preferencesManager.applyThemeSettings(from: appState.preferences)
    }
    
    /// Check if environment analysis should be performed on launch
    private func checkForEnvironmentAnalysis() {
        if appState.preferences.analyzeEnvironmentOnLaunch && !appState.isAnalyzingEnvironment {
            appState.startEnvironmentAnalysis()
        }
    }
    
    /// Get the preferred color scheme based on user preferences
    /// - Returns: The color scheme to use
    private func getPreferredColorScheme() -> ColorScheme? {
        switch appState.preferences.theme {
        case .light:
            return .light
        case .dark:
            return .dark
        case .system:
            return nil // Use system setting
        }
    }
}

// MARK: - Preview

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(AppState())
    }
}

// MARK: - Placeholder Views

/// Placeholder for the Dashboard View
struct DashboardView: View {
    var body: some View {
        Text("Dashboard View")
            .font(.largeTitle)
            .padding()
    }
}

/// Placeholder for the Focus Session View
struct FocusSessionView: View {
    var body: some View {
        Text("Focus Session View")
            .font(.largeTitle)
            .padding()
    }
}

/// Placeholder for the Soundscape Library View
struct SoundscapeLibraryView: View {
    var body: some View {
        Text("Soundscape Library View")
            .font(.largeTitle)
            .padding()
    }
}

/// Placeholder for the Statistics View
struct StatisticsView: View {
    var body: some View {
        Text("Statistics View")
            .font(.largeTitle)
            .padding()
    }
}

/// Placeholder for the Settings View
struct SettingsView: View {
    var body: some View {
        Text("Settings View")
            .font(.largeTitle)
            .padding()
    }
}

