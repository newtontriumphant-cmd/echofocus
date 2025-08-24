# EchoFocus Architecture

This document provides an overview of the EchoFocus app architecture, explaining the key components and how they interact.

## Overview

EchoFocus is built using a modern iOS architecture with SwiftUI for the user interface and a combination of AVFoundation and Accelerate frameworks for audio processing. The app follows a reactive programming model using Combine for state management and data flow.

## Core Components

### 1. App Structure

- **EchoFocusApp**: The main app entry point using the SwiftUI App lifecycle
- **ContentView**: The root view that manages the tab-based navigation
- **AppState**: The central state container that manages the app's state and coordinates between components

### 2. Audio Processing Pipeline

![Audio Pipeline](Documentation/AudioPipeline.md)

The audio processing pipeline is the heart of EchoFocus, responsible for analyzing the environment and generating adaptive counter-sounds:

- **AudioManager**: Coordinates all audio processing, manages the AVAudioEngine, and provides real-time audio data
- **FFTAnalyzer**: Performs Fast Fourier Transform analysis on audio input to extract frequency information
- **NoiseClassifier**: Identifies types of noise based on frequency patterns
- **SoundGenerator**: Creates counter-sounds based on the analyzed environment and selected soundscape

The pipeline follows these steps:
1. Capture audio input from the device microphone
2. Analyze the audio using FFT to extract frequency information
3. Classify the noise types present in the environment
4. Generate appropriate counter-sounds based on the analysis and selected soundscape
5. Mix and play the counter-sounds through the device speakers

### 3. Data Models

- **EnvironmentProfile**: Represents the analysis of the user's audio environment
- **FocusSession**: Represents a single focus session with timing, environment, and soundscape information
- **Soundscape**: Represents a soundscape for focus enhancement with various properties
- **UserPreferences**: Stores user preferences for the app

### 4. Services

- **SoundscapeManager**: Manages the library of soundscapes and user favorites
- **StatisticsManager**: Tracks and analyzes focus session data
- **PreferencesManager**: Handles user preferences and settings

### 5. User Interface

The UI is organized into several main screens:

- **DashboardView**: The main screen showing environment analysis and quick access to focus sessions
- **FocusSessionView**: The active session screen with timer, controls, and audio visualization
- **SoundscapeLibraryView**: Browse and manage soundscapes
- **StatisticsView**: View focus history and analytics
- **SettingsView**: Configure app preferences

## Data Flow

EchoFocus uses a unidirectional data flow pattern:

1. User interactions trigger actions in the UI
2. Actions are dispatched to the AppState
3. AppState updates its published properties and coordinates with services
4. UI components react to state changes via @EnvironmentObject

This pattern ensures predictable state management and makes the app easier to debug and maintain.

## Audio Processing Details

### FFT Analysis

The FFT (Fast Fourier Transform) analysis converts time-domain audio signals into frequency-domain representations, allowing the app to understand the frequency content of the environment:

1. Audio is captured in small buffers (typically 2048-4096 samples)
2. A window function (Hann window) is applied to reduce spectral leakage
3. The FFT is computed using the vDSP framework for optimal performance
4. The resulting frequency spectrum is analyzed to identify noise characteristics

### Noise Classification

Noise classification uses pattern recognition to identify common types of environmental noise:

1. Extract features from the frequency spectrum (energy in different bands, spectral centroid, etc.)
2. Compare these features against known patterns for different noise types
3. Calculate confidence scores for each noise type
4. Return the most likely noise types present in the environment

### Adaptive Sound Generation

The sound generation system creates counter-sounds tailored to the environment:

1. For active noise cancellation, it generates phase-inverted versions of the input audio
2. For masking sounds (white/pink/brown noise), it generates the appropriate noise profile
3. For ambient and nature sounds, it synthesizes or plays back pre-recorded audio
4. The sounds are mixed and adjusted based on the soundscape intensity setting

## Persistence

EchoFocus uses several persistence mechanisms:

- **UserDefaults**: Stores user preferences, session history, and soundscape favorites
- **JSON Encoding/Decoding**: Used to serialize and deserialize model objects for storage

## Future Extensibility

The architecture is designed to be extensible for future enhancements:

- **Machine Learning Integration**: The NoiseClassifier can be replaced with an ML-based classifier
- **Cloud Sync**: The persistence layer can be extended to support iCloud or custom backend sync
- **HealthKit Integration**: The StatisticsManager can be extended to integrate with HealthKit
- **WatchOS Support**: The core models and services can be shared with a WatchOS extension

## Performance Considerations

Audio processing is performance-critical, so several optimizations are in place:

- **Hardware Acceleration**: Uses vDSP for efficient signal processing
- **Buffer Management**: Reuses audio buffers to minimize memory allocations
- **Background Processing**: Supports background audio mode for uninterrupted sessions
- **Quality Settings**: Allows users to adjust audio quality based on device capabilities

