import Foundation
import AVFoundation
import Accelerate

/// Performs Fast Fourier Transform (FFT) analysis on audio data
class FFTAnalyzer {
    // MARK: - Private Properties
    
    /// The FFT setup for vDSP
    private var fftSetup: vDSP_DFT_Setup?
    
    /// The size of the FFT
    private let fftSize: Int
    
    /// Window function for the FFT
    private var window: [Float]
    
    /// Real part of the FFT output
    private var realOut: [Float]
    
    /// Imaginary part of the FFT output
    private var imagOut: [Float]
    
    /// Magnitude spectrum
    private var magnitudes: [Float]
    
    // MARK: - Initialization
    
    /// Initialize with a specific FFT size
    /// - Parameter fftSize: The size of the FFT (default: 2048)
    init(fftSize: Int = 2048) {
        self.fftSize = fftSize
        
        // Create FFT setup
        self.fftSetup = vDSP_DFT_zop_CreateSetup(
            nil,
            vDSP_Length(fftSize),
            vDSP_DFT_Direction.FORWARD
        )
        
        // Create Hann window for better frequency resolution
        self.window = [Float](repeating: 0, count: fftSize)
        vDSP_hann_window(&window, vDSP_Length(fftSize), Int32(vDSP_HANN_NORM))
        
        // Initialize output arrays
        self.realOut = [Float](repeating: 0, count: fftSize)
        self.imagOut = [Float](repeating: 0, count: fftSize)
        self.magnitudes = [Float](repeating: 0, count: fftSize / 2)
    }
    
    deinit {
        // Clean up FFT setup
        if let fftSetup = fftSetup {
            vDSP_DFT_DestroySetup(fftSetup)
        }
    }
    
    // MARK: - Analysis Methods
    
    /// Analyze an audio buffer using FFT
    /// - Parameters:
    ///   - buffer: The audio buffer to analyze
    ///   - sampleRate: The sample rate of the audio
    /// - Returns: Array of frequency magnitudes
    func analyze(buffer: AVAudioPCMBuffer, sampleRate: Float) -> [Float] {
        guard let channelData = buffer.floatChannelData?[0] else {
            return []
        }
        
        let frameCount = Int(buffer.frameLength)
        
        // If we have more frames than FFT size, just use the first fftSize frames
        let count = min(frameCount, fftSize)
        
        // Create a temporary buffer for the input data
        var input = [Float](repeating: 0, count: fftSize)
        
        // Copy the audio data to the input buffer
        for i in 0..<count {
            input[i] = channelData[i]
        }
        
        // Apply window function to the input data
        vDSP_vmul(input, 1, window, 1, &input, 1, vDSP_Length(count))
        
        // Perform the FFT
        performFFT(input: input)
        
        // Calculate magnitudes
        calculateMagnitudes()
        
        // Normalize the magnitudes
        normalizeMagnitudes()
        
        return magnitudes
    }
    
    /// Perform the FFT on input data
    /// - Parameter input: The input audio data
    private func performFFT(input: [Float]) {
        // Split the input into real and imaginary parts
        var realIn = input
        var imagIn = [Float](repeating: 0, count: fftSize)
        
        // Perform the FFT
        vDSP_DFT_Execute(
            fftSetup!,
            &realIn,
            &imagIn,
            &realOut,
            &imagOut
        )
    }
    
    /// Calculate magnitude spectrum from real and imaginary parts
    private func calculateMagnitudes() {
        // We only need the first half of the FFT output (Nyquist theorem)
        let halfSize = fftSize / 2
        
        // Calculate magnitude for each frequency bin
        for i in 0..<halfSize {
            let real = realOut[i]
            let imag = imagOut[i]
            
            // Magnitude = sqrt(real^2 + imag^2)
            magnitudes[i] = sqrt(real * real + imag * imag)
        }
    }
    
    /// Normalize the magnitude spectrum
    private func normalizeMagnitudes() {
        // Find the maximum magnitude
        var max: Float = 0
        vDSP_maxv(magnitudes, 1, &max, vDSP_Length(magnitudes.count))
        
        // If max is too small, avoid division by zero
        if max < 0.001 {
            max = 1.0
        }
        
        // Normalize all magnitudes to range 0-1
        var scale = 1.0 / max
        vDSP_vsmul(magnitudes, 1, &scale, &magnitudes, 1, vDSP_Length(magnitudes.count))
    }
    
    /// Get the frequency for a specific bin index
    /// - Parameters:
    ///   - binIndex: The bin index
    ///   - sampleRate: The sample rate of the audio
    /// - Returns: The frequency in Hz
    func frequencyForBin(_ binIndex: Int, sampleRate: Float) -> Float {
        return Float(binIndex) * sampleRate / Float(fftSize)
    }
}

