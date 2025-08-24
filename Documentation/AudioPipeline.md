# EchoFocus Audio Processing Pipeline

This document provides a detailed explanation of the audio processing pipeline in EchoFocus.

## Overview

The audio processing pipeline is the core technology behind EchoFocus, enabling real-time analysis of the environment and generation of adaptive counter-sounds. The pipeline leverages Apple's AVFoundation and Accelerate frameworks to achieve professional-grade audio processing with low latency.

## Pipeline Architecture

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│  Microphone │────▶│  FFT        │────▶│  Noise      │────▶│  Sound      │
│  Input      │     │  Analysis   │     │  Classifier │     │  Generator  │
└─────────────┘     └─────────────┘     └─────────────┘     └─────────────┘
                           │                    │                   │
                           ▼                    ▼                   ▼
                    ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
                    │  Frequency  │     │  Noise Type │     │  Counter    │
                    │  Spectrum   │     │  Detection  │     │  Sounds     │
                    └─────────────┘     └─────────────┘     └─────────────┘
                                                                   │
                                                                   ▼
                                                            ┌─────────────┐
                                                            │  Speaker    │
                                                            │  Output     │
                                                            └─────────────┘
```

## Components

### 1. AudioManager

The AudioManager is the central coordinator for all audio processing. It:

- Configures the AVAudioSession for recording and playback
- Sets up the AVAudioEngine with appropriate nodes and connections
- Installs audio taps for real-time processing
- Manages the audio processing state (analyzing, processing, paused)
- Coordinates between the FFTAnalyzer, NoiseClassifier, and SoundGenerator
- Provides audio level data for visualization

Key methods:
- `setupAudioSession()`: Configures the audio session for the app
- `startEnvironmentAnalysis()`: Begins analyzing the environment
- `startAudioProcessing(with:)`: Starts processing audio with a specific soundscape
- `processAudioBuffer(_:sampleRate:)`: Processes audio buffers for analysis
- `processForNoiseCancellation(_:sampleRate:)`: Processes audio for noise cancellation

### 2. FFTAnalyzer

The FFTAnalyzer performs Fast Fourier Transform analysis on audio data to extract frequency information:

- Uses vDSP for hardware-accelerated FFT computation
- Applies window functions to improve frequency resolution
- Calculates magnitude spectrum from complex FFT output
- Normalizes the spectrum for consistent analysis

Key methods:
- `analyze(buffer:sampleRate:)`: Performs FFT analysis on an audio buffer
- `performFFT(input:)`: Executes the FFT operation
- `calculateMagnitudes()`: Converts complex FFT output to magnitude spectrum
- `frequencyForBin(_:sampleRate:)`: Maps FFT bin index to frequency in Hz

### 3. NoiseClassifier

The NoiseClassifier identifies types of noise based on frequency patterns:

- Extracts features from the frequency spectrum
- Compares against known patterns for different noise types
- Calculates confidence scores for each noise type
- Returns the most likely noise types present

Key methods:
- `classifyNoise(frequencyData:sampleRate:)`: Identifies noise types from frequency data
- `extractFeatures(from:)`: Extracts relevant features from frequency data
- `calculateConfidence(for:with:)`: Determines confidence score for a noise type

### 4. SoundGenerator

The SoundGenerator creates counter-sounds based on the analyzed environment and selected soundscape:

- Generates different types of noise (white, pink, brown)
- Creates ambient and nature soundscapes
- Implements active noise cancellation through phase inversion
- Applies filters and effects to shape the sound

Key methods:
- `generateCounterSound(for:soundscape:sampleRate:)`: Creates a counter-sound for an input buffer
- `generateWhiteNoise(count:)`: Generates white noise samples
- `generatePinkNoise(count:)`: Generates pink noise with 1/f spectrum
- `generateBrownNoise(count:)`: Generates brown noise with 1/f² spectrum
- `applyLowPassFilter(to:cutoffFrequency:sampleRate:)`: Applies low-pass filtering

## Signal Flow

1. **Input Capture**:
   - Audio is captured from the device microphone via AVAudioEngine's inputNode
   - The audio is delivered in buffers (typically 4096 samples)

2. **FFT Analysis**:
   - The audio buffer is windowed using a Hann window
   - FFT is performed to convert to frequency domain
   - Magnitude spectrum is calculated and normalized

3. **Noise Classification**:
   - Features are extracted from the frequency spectrum
   - Noise types are identified based on spectral patterns
   - Confidence scores are calculated for each noise type

4. **Environment Profile Creation**:
   - An EnvironmentProfile is created from the analysis results
   - Includes noise level, dominant noise types, and frequency spectrum
   - Used to recommend appropriate soundscapes

5. **Counter-Sound Generation**:
   - Based on the selected soundscape type:
     - White/Pink/Brown noise is generated
     - Ambient or nature sounds are synthesized
     - Active cancellation creates phase-inverted audio
   - The sound is adjusted based on intensity settings

6. **Output Playback**:
   - Counter-sounds are scheduled on the AVAudioPlayerNode
   - Mixed with other audio if needed
   - Played through the device speakers

## Performance Optimizations

Several optimizations ensure efficient real-time processing:

- **Pre-generated Noise Buffers**: Common noise types are pre-generated
- **Buffer Reuse**: Audio buffers are reused to minimize allocations
- **vDSP Acceleration**: Uses hardware-accelerated DSP functions
- **Adaptive Quality**: Audio quality adjusts based on device capabilities
- **Background Processing**: Supports background audio mode

## Customization Points

The pipeline provides several customization points:

- **Soundscape Types**: Different sound generation strategies
- **Intensity Levels**: Adjustable strength of counter-sounds
- **Quality Settings**: Configurable sample rate and FFT size
- **Analysis Sensitivity**: Adjustable thresholds for noise detection

## Future Enhancements

The pipeline is designed for future enhancements:

- **Machine Learning Classification**: Replace heuristic-based classification with ML models
- **Advanced DSP Algorithms**: Implement more sophisticated noise cancellation
- **Custom Filter Design**: Allow user-defined frequency response curves
- **Spatial Audio**: Add support for directional noise cancellation

