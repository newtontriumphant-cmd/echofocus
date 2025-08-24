import Foundation
import AVFoundation
import Accelerate

/// Generates counter-sounds for noise cancellation
class SoundGenerator {
    // MARK: - Private Properties
    
    /// Buffer for generating white noise
    private var whiteNoiseBuffer: [Float] = []
    
    /// Buffer for generating pink noise
    private var pinkNoiseBuffer: [Float] = []
    
    /// Buffer for generating brown noise
    private var brownNoiseBuffer: [Float] = []
    
    /// Random number generator
    private var rng = SystemRandomNumberGenerator()
    
    // MARK: - Initialization
    
    init() {
        // Pre-generate noise buffers
        generateNoiseBuffers()
    }
    
    // MARK: - Sound Generation Methods
    
    /// Generate a counter-sound for an input buffer
    /// - Parameters:
    ///   - buffer: The input audio buffer
    ///   - soundscape: The soundscape to use
    ///   - sampleRate: The sample rate of the audio
    /// - Returns: Array of counter-sound samples
    func generateCounterSound(for buffer: AVAudioPCMBuffer, soundscape: Soundscape, sampleRate: Float) -> [Float] {
        guard let channelData = buffer.floatChannelData?[0] else {
            return []
        }
        
        let frameCount = Int(buffer.frameLength)
        var counterSound = [Float](repeating: 0, count: frameCount)
        
        // Generate different types of counter-sounds based on soundscape type
        switch soundscape.type {
        case .whitePink:
            // Mix of white and pink noise
            let whiteNoise = generateWhiteNoise(count: frameCount)
            let pinkNoise = generatePinkNoise(count: frameCount)
            
            // Mix white and pink noise (70% pink, 30% white)
            vDSP_vsmul(whiteNoise, 1, [0.3], &whiteNoise, 1, vDSP_Length(frameCount))
            vDSP_vsmul(pinkNoise, 1, [0.7], &pinkNoise, 1, vDSP_Length(frameCount))
            vDSP_vadd(whiteNoise, 1, pinkNoise, 1, &counterSound, 1, vDSP_Length(frameCount))
            
        case .brown:
            // Brown noise
            counterSound = generateBrownNoise(count: frameCount)
            
        case .ambient:
            // Ambient soundscape (simulated)
            counterSound = generateAmbientSound(count: frameCount, sampleRate: sampleRate)
            
        case .nature:
            // Nature soundscape (simulated)
            counterSound = generateNatureSound(count: frameCount, sampleRate: sampleRate)
            
        case .active:
            // Active noise cancellation (phase-inverted input)
            for i in 0..<frameCount {
                // Phase inversion with some processing
                counterSound[i] = -channelData[i] * 0.95
            }
            
            // Apply some filtering to avoid feedback
            applyLowPassFilter(to: &counterSound, cutoffFrequency: 2000, sampleRate: sampleRate)
            
        case .custom:
            // Custom soundscape (mix of different techniques)
            let whiteNoise = generateWhiteNoise(count: frameCount)
            let pinkNoise = generatePinkNoise(count: frameCount)
            let brownNoise = generateBrownNoise(count: frameCount)
            
            // Mix based on frequency content of input
            let inputSpectrum = analyzeFrequencyContent(channelData, count: frameCount)
            let mixRatios = calculateMixRatios(from: inputSpectrum)
            
            vDSP_vsmul(whiteNoise, 1, [mixRatios.white], &whiteNoise, 1, vDSP_Length(frameCount))
            vDSP_vsmul(pinkNoise, 1, [mixRatios.pink], &pinkNoise, 1, vDSP_Length(frameCount))
            vDSP_vsmul(brownNoise, 1, [mixRatios.brown], &brownNoise, 1, vDSP_Length(frameCount))
            
            vDSP_vadd(whiteNoise, 1, pinkNoise, 1, &counterSound, 1, vDSP_Length(frameCount))
            vDSP_vadd(counterSound, 1, brownNoise, 1, &counterSound, 1, vDSP_Length(frameCount))
        }
        
        // Apply intensity adjustment based on soundscape intensity
        var intensityFactor: Float
        switch soundscape.intensity {
        case .gentle:
            intensityFactor = 0.4
        case .moderate:
            intensityFactor = 0.7
        case .strong:
            intensityFactor = 0.9
        }
        
        vDSP_vsmul(counterSound, 1, [intensityFactor], &counterSound, 1, vDSP_Length(frameCount))
        
        return counterSound
    }
    
    /// Generate white noise
    /// - Parameter count: Number of samples to generate
    /// - Returns: Array of white noise samples
    func generateWhiteNoise(count: Int) -> [Float] {
        if whiteNoiseBuffer.count != count {
            whiteNoiseBuffer = [Float](repeating: 0, count: count)
        }
        
        // Generate random values between -1 and 1
        for i in 0..<count {
            whiteNoiseBuffer[i] = Float.random(in: -1...1, using: &rng)
        }
        
        return whiteNoiseBuffer
    }
    
    /// Generate pink noise
    /// - Parameter count: Number of samples to generate
    /// - Returns: Array of pink noise samples
    func generatePinkNoise(count: Int) -> [Float] {
        if pinkNoiseBuffer.count != count {
            pinkNoiseBuffer = [Float](repeating: 0, count: count)
        }
        
        // Generate white noise first
        let whiteNoise = generateWhiteNoise(count: count)
        
        // Apply pink noise filter (1/f spectrum)
        // This is a simplified implementation using a basic filter
        var b0: Float = 0
        var b1: Float = 0
        var b2: Float = 0
        var b3: Float = 0
        var b4: Float = 0
        var b5: Float = 0
        var b6: Float = 0
        
        for i in 0..<count {
            let white = whiteNoise[i]
            
            // Pink noise filter coefficients
            b0 = 0.99886 * b0 + white * 0.0555179
            b1 = 0.99332 * b1 + white * 0.0750759
            b2 = 0.96900 * b2 + white * 0.1538520
            b3 = 0.86650 * b3 + white * 0.3104856
            b4 = 0.55000 * b4 + white * 0.5329522
            b5 = -0.7616 * b5 - white * 0.0168980
            
            // Combine outputs
            pinkNoiseBuffer[i] = b0 + b1 + b2 + b3 + b4 + b5 + b6 + white * 0.5362
            
            // Clip to prevent excessive values
            pinkNoiseBuffer[i] = max(-1.0, min(1.0, pinkNoiseBuffer[i] * 0.11))
        }
        
        return pinkNoiseBuffer
    }
    
    /// Generate brown noise
    /// - Parameter count: Number of samples to generate
    /// - Returns: Array of brown noise samples
    func generateBrownNoise(count: Int) -> [Float] {
        if brownNoiseBuffer.count != count {
            brownNoiseBuffer = [Float](repeating: 0, count: count)
        }
        
        // Generate white noise first
        let whiteNoise = generateWhiteNoise(count: count)
        
        // Apply brown noise filter (1/f^2 spectrum)
        var lastValue: Float = 0
        
        for i in 0..<count {
            // Brown noise is integrated white noise with a leak
            let white = whiteNoise[i] * 0.1
            lastValue = (lastValue + white) * 0.9
            
            // Clip to prevent excessive values
            brownNoiseBuffer[i] = max(-1.0, min(1.0, lastValue))
        }
        
        return brownNoiseBuffer
    }
    
    /// Generate ambient sound (simulated)
    /// - Parameters:
    ///   - count: Number of samples to generate
    ///   - sampleRate: The sample rate of the audio
    /// - Returns: Array of ambient sound samples
    func generateAmbientSound(count: Int, sampleRate: Float) -> [Float] {
        // This is a simplified implementation that creates a gentle ambient sound
        // In a real app, this would use more sophisticated synthesis or samples
        
        var ambient = [Float](repeating: 0, count: count)
        
        // Mix of filtered noise and gentle tones
        let noise = generatePinkNoise(count: count)
        
        // Apply strong low-pass filter to create a gentle background
        applyLowPassFilter(to: &ambient, cutoffFrequency: 800, sampleRate: sampleRate)
        
        // Add some gentle sine tones
        addSineTone(to: &ambient, frequency: 174.6, amplitude: 0.05, sampleRate: sampleRate) // F3
        addSineTone(to: &ambient, frequency: 220.0, amplitude: 0.04, sampleRate: sampleRate) // A3
        addSineTone(to: &ambient, frequency: 261.6, amplitude: 0.03, sampleRate: sampleRate) // C4
        addSineTone(to: &ambient, frequency: 329.6, amplitude: 0.02, sampleRate: sampleRate) // E4
        
        // Mix with filtered noise
        vDSP_vsmul(noise, 1, [0.1], &noise, 1, vDSP_Length(count))
        vDSP_vadd(ambient, 1, noise, 1, &ambient, 1, vDSP_Length(count))
        
        return ambient
    }
    
    /// Generate nature sound (simulated)
    /// - Parameters:
    ///   - count: Number of samples to generate
    ///   - sampleRate: The sample rate of the audio
    /// - Returns: Array of nature sound samples
    func generateNatureSound(count: Int, sampleRate: Float) -> [Float] {
        // This is a simplified implementation that creates a nature-like sound
        // In a real app, this would use more sophisticated synthesis or samples
        
        var nature = [Float](repeating: 0, count: count)
        
        // Base of brown noise for water/wind effect
        let brownNoise = generateBrownNoise(count: count)
        vDSP_vsmul(brownNoise, 1, [0.3], &nature, 1, vDSP_Length(count))
        
        // Add some filtered noise for "wind"
        var wind = generatePinkNoise(count: count)
        applyBandPassFilter(to: &wind, lowCutoff: 500, highCutoff: 3000, sampleRate: sampleRate)
        
        // Modulate wind amplitude with slow sine wave for natural variation
        for i in 0..<count {
            let modulation = 0.1 + 0.05 * sin(2 * Float.pi * 0.1 * Float(i) / sampleRate)
            wind[i] *= modulation
        }
        
        // Add wind to nature sound
        vDSP_vadd(nature, 1, wind, 1, &nature, 1, vDSP_Length(count))
        
        // Add occasional "bird chirp" (simplified)
        let chirpInterval = Int(sampleRate * 3) // Chirp every 3 seconds
        let chirpLength = Int(sampleRate * 0.1) // 100ms chirp
        
        for i in stride(from: Int.random(in: 0..<chirpInterval), to: count, by: chirpInterval) {
            if i + chirpLength < count {
                for j in 0..<chirpLength {
                    let chirpTime = Float(j) / Float(chirpLength)
                    let envelope = sin(Float.pi * chirpTime)
                    let frequency = 3000 + 1000 * sin(2 * Float.pi * 20 * chirpTime)
                    let sample = envelope * 0.1 * sin(2 * Float.pi * frequency * Float(j) / sampleRate)
                    nature[i + j] += sample
                }
            }
        }
        
        return nature
    }
    
    // MARK: - Helper Methods
    
    /// Apply a low-pass filter to a signal
    /// - Parameters:
    ///   - signal: The signal to filter
    ///   - cutoffFrequency: The cutoff frequency in Hz
    ///   - sampleRate: The sample rate of the audio
    private func applyLowPassFilter(to signal: inout [Float], cutoffFrequency: Float, sampleRate: Float) {
        // Simple one-pole low-pass filter
        let dt = 1.0 / sampleRate
        let rc = 1.0 / (2 * Float.pi * cutoffFrequency)
        let alpha = dt / (dt + rc)
        
        var filteredSignal = signal
        
        for i in 1..<signal.count {
            filteredSignal[i] = filteredSignal[i-1] + alpha * (signal[i] - filteredSignal[i-1])
        }
        
        signal = filteredSignal
    }
    
    /// Apply a band-pass filter to a signal
    /// - Parameters:
    ///   - signal: The signal to filter
    ///   - lowCutoff: The low cutoff frequency in Hz
    ///   - highCutoff: The high cutoff frequency in Hz
    ///   - sampleRate: The sample rate of the audio
    private func applyBandPassFilter(to signal: inout [Float], lowCutoff: Float, highCutoff: Float, sampleRate: Float) {
        // Apply low-pass and high-pass in sequence
        var highPassSignal = signal
        
        // High-pass filter (to remove frequencies below lowCutoff)
        let dtHigh = 1.0 / sampleRate
        let rcHigh = 1.0 / (2 * Float.pi * lowCutoff)
        let alphaHigh = rcHigh / (dtHigh + rcHigh)
        
        var prevInput: Float = 0
        var prevOutput: Float = 0
        
        for i in 0..<signal.count {
            highPassSignal[i] = alphaHigh * (prevOutput + signal[i] - prevInput)
            prevInput = signal[i]
            prevOutput = highPassSignal[i]
        }
        
        // Low-pass filter (to remove frequencies above highCutoff)
        applyLowPassFilter(to: &highPassSignal, cutoffFrequency: highCutoff, sampleRate: sampleRate)
        
        signal = highPassSignal
    }
    
    /// Add a sine tone to a signal
    /// - Parameters:
    ///   - signal: The signal to modify
    ///   - frequency: The frequency of the sine tone in Hz
    ///   - amplitude: The amplitude of the sine tone
    ///   - sampleRate: The sample rate of the audio
    private func addSineTone(to signal: inout [Float], frequency: Float, amplitude: Float, sampleRate: Float) {
        for i in 0..<signal.count {
            let time = Float(i) / sampleRate
            signal[i] += amplitude * sin(2 * Float.pi * frequency * time)
        }
    }
    
    /// Analyze the frequency content of a signal
    /// - Parameters:
    ///   - signal: The signal to analyze
    ///   - count: The number of samples
    /// - Returns: A simple frequency spectrum
    private func analyzeFrequencyContent(_ signal: UnsafePointer<Float>, count: Int) -> [Float] {
        // This is a very simplified frequency analysis
        // In a real app, this would use FFT for proper spectral analysis
        
        // Divide the spectrum into 3 bands: low, mid, high
        var lowEnergy: Float = 0
        var midEnergy: Float = 0
        var highEnergy: Float = 0
        
        // Apply simple filters to estimate energy in each band
        var prevLow: Float = 0
        var prevMid: Float = 0
        var prevHigh: Float = 0
        
        for i in 0..<count {
            let sample = signal[i]
            
            // Low-pass filter for low frequencies
            prevLow = 0.95 * prevLow + 0.05 * sample
            lowEnergy += prevLow * prevLow
            
            // Band-pass filter for mid frequencies
            prevMid = 0.9 * prevMid + 0.1 * (sample - prevLow)
            midEnergy += prevMid * prevMid
            
            // High-pass filter for high frequencies
            prevHigh = 0.8 * prevHigh + 0.2 * (sample - prevLow - prevMid)
            highEnergy += prevHigh * prevHigh
        }
        
        // Normalize energies
        let totalEnergy = lowEnergy + midEnergy + highEnergy
        if totalEnergy > 0 {
            lowEnergy /= totalEnergy
            midEnergy /= totalEnergy
            highEnergy /= totalEnergy
        }
        
        return [lowEnergy, midEnergy, highEnergy]
    }
    
    /// Calculate mix ratios for different noise types based on input spectrum
    /// - Parameter spectrum: The frequency spectrum
    /// - Returns: Mix ratios for white, pink, and brown noise
    private func calculateMixRatios(from spectrum: [Float]) -> (white: Float, pink: Float, brown: Float) {
        guard spectrum.count >= 3 else {
            return (white: 0.33, pink: 0.33, brown: 0.33)
        }
        
        let lowEnergy = spectrum[0]
        let midEnergy = spectrum[1]
        let highEnergy = spectrum[2]
        
        // Adjust noise mix based on frequency content
        // - Brown noise for low frequencies
        // - Pink noise for mid frequencies
        // - White noise for high frequencies
        
        // Base ratios
        var brownRatio = 0.2 + 0.6 * lowEnergy
        var pinkRatio = 0.2 + 0.6 * midEnergy
        var whiteRatio = 0.2 + 0.6 * highEnergy
        
        // Normalize to ensure sum is 1.0
        let total = brownRatio + pinkRatio + whiteRatio
        if total > 0 {
            brownRatio /= total
            pinkRatio /= total
            whiteRatio /= total
        }
        
        return (white: whiteRatio, pink: pinkRatio, brown: brownRatio)
    }
    
    /// Pre-generate noise buffers for efficiency
    private func generateNoiseBuffers() {
        // Generate standard-sized buffers that can be reused
        let standardSize = 4096
        
        // Generate white noise
        whiteNoiseBuffer = [Float](repeating: 0, count: standardSize)
        for i in 0..<standardSize {
            whiteNoiseBuffer[i] = Float.random(in: -1...1, using: &rng)
        }
        
        // Generate pink noise
        pinkNoiseBuffer = [Float](repeating: 0, count: standardSize)
        var b0: Float = 0
        var b1: Float = 0
        var b2: Float = 0
        var b3: Float = 0
        var b4: Float = 0
        var b5: Float = 0
        var b6: Float = 0
        
        for i in 0..<standardSize {
            let white = whiteNoiseBuffer[i]
            
            b0 = 0.99886 * b0 + white * 0.0555179
            b1 = 0.99332 * b1 + white * 0.0750759
            b2 = 0.96900 * b2 + white * 0.1538520
            b3 = 0.86650 * b3 + white * 0.3104856
            b4 = 0.55000 * b4 + white * 0.5329522
            b5 = -0.7616 * b5 - white * 0.0168980
            
            pinkNoiseBuffer[i] = b0 + b1 + b2 + b3 + b4 + b5 + b6 + white * 0.5362
            pinkNoiseBuffer[i] = max(-1.0, min(1.0, pinkNoiseBuffer[i] * 0.11))
        }
        
        // Generate brown noise
        brownNoiseBuffer = [Float](repeating: 0, count: standardSize)
        var lastValue: Float = 0
        
        for i in 0..<standardSize {
            let white = whiteNoiseBuffer[i] * 0.1
            lastValue = (lastValue + white) * 0.9
            brownNoiseBuffer[i] = max(-1.0, min(1.0, lastValue))
        }
    }
}

