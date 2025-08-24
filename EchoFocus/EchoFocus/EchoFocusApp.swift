import SwiftUI

@main
struct EchoFocusApp: App {
    // Create our app state as an environment object
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .onAppear {
                    // Initialize audio session when app appears
                    appState.audioManager.setupAudioSession()
                }
        }
    }
}

