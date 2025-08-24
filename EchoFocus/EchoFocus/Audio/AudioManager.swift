import Foundation
import AVFoundation
import Combine
import Accelerate

/// Manages all audio processing for the app
class AudioManager: ObservableObject {
    // MARK: - Published Properties
    
    /// The current audio analysis data
    @Published var environmentAnalysis: AudioAnalysis?
    
    /// Whether audio processing is active
    @Published var isProcessing: Bool = false
    
    /// Whether environment analysis is active
    @Published var isAnalyzing: Bool = false
    
    /// The current audio levels (for visualization)
    @Published var audioLevels: [Float] = Array(repeating: 0, count: 50)
    
    /// The current counter-sound levels (for visualization)
    @Published var counterSoundLevels: [Float] = Array(repeating: 0, count: 50)
    
    // MARK: - Private Properties
    
    /// The audio engine for processing
    private var audioEngine: AVAudioEngine?
    
    /// The input node for capturing audio
    private var inputNode: AVAudioInputNode?
    
    /// The mixer node for processing audio
    private var mixerNode: AVAudioMixerNode?
    
    /// The player node for playback
    private var playerNode: AVAudioPlayerNode?
    
    /// The FFT analyzer for frequency analysis
    private var fftAnalyzer: FFTAnalyzer?
    
    /// The sound generator for creating counter-sounds
    private var soundGenerator: SoundGenerator?
    
    /// The noise classifier for identifying noise types
    private var noiseClassifier: NoiseClassifier?
    
    /// Timer for periodic analysis updates
    private var analysisTimer: Timer?
    
    /// Cancellables for managing Combine subscriptions
    private var cancellables = Set<AnyCancellable>()
    
    /// The current soundscape being used
    private var currentSoundscape: Soundscape?
    
    // MARK: - Initialization
    
    init() {
        setupAudioComponents()
    }
    
    // MARK: - Setup Methods
    
    /// Set up the audio session for the app
    func setupAudioSession() {
        let session = AVAudioSession.sharedInstance()
        
        do {
            try session.setCategory(.playAndRecord, options: [.defaultToSpeaker, .allowBluetooth])
            try session.setActive(true)
        } catch {
            print("Failed to set up audio session: \(error.localizedDescription)")
        }
    }
    
    /// Set up the audio processing components
    private func setupAudioComponents() {
        // Create audio engine
        audioEngine = AVAudioEngine()
        
        guard let audioEngine = audioEngine else { return }
        
        // Get input node
        inputNode = audioEngine.inputNode
        
        // Create mixer node
        mixerNode = AVAudioMixerNode()
        if let mixerNode = mixerNode {
            audioEngine.attach(mixerNode)
        }
        
        // Create player node
        playerNode = AVAudioPlayerNode()
        if let playerNode = playerNode {
            audioEngine.attach(playerNode)
        }
        
        // Connect nodes
        if let inputNode = inputNode, let mixerNode = mixerNode {
            audioEngine.connect(inputNode, to: mixerNode, format: inputNode.outputFormat(forBus: 0))
        }
        
        if let mixerNode = mixerNode, let playerNode = playerNode {
            audioEngine.connect(playerNode, to: mixerNode, format: playerNode.outputFormat(forBus: 0))
        }
        
        if let mixerNode = mixerNode {
            audioEngine.connect(mixerNode, to: audioEngine.mainMixerNode, format: mixerNode.outputFormat(forBus: 0))
        }
        
        // Create audio processing components
        fftAnalyzer = FFTAnalyzer()
        soundGenerator = SoundGenerator()
        noiseClassifier = NoiseClassifier()
        
        // Set up tap for audio analysis
        setupAudioTap()
    }
    
    /// Set up the audio tap for real-time analysis
    private func setupAudioTap() {
        guard let inputNode = inputNode else { return }
        
        let format = inputNode.outputFormat(forBus: 0)
        let sampleRate = Float(format.sampleRate)
        
        inputNode.installTap(onBus: 0, bufferSize: 4096, format: format) { [weak self] buffer, time in
            guard let self = self else { return }
            
            // Process audio buffer for analysis
            if self.isAnalyzing {
                self.processAudioBuffer(buffer, sampleRate: sampleRate)
            }
            
            // Process audio buffer for noise cancellation
            if self.isProcessing {
                self.processForNoiseCancellation(buffer, sampleRate: sampleRate)
            }
        }
    }
    
    // MARK: - Audio Processing Methods
    
    /// Process an audio buffer for analysis
    /// - Parameters:
    ///   - buffer: The audio buffer to process
    ///   - sampleRate: The sample rate of the audio
    private func processAudioBuffer(_ buffer: AVAudioPCMBuffer, sampleRate: Float) {
        guard let fftAnalyzer = fftAnalyzer,
              let noiseClassifier = noiseClassifier else { return }
        
        // Perform FFT analysis
        let frequencyData = fftAnalyzer.analyze(buffer: buffer, sampleRate: sampleRate)
        
        // Extract amplitude data
        let amplitudeData = extractAmplitudeData(from: buffer)
        
        // Update audio levels for visualization
        DispatchQueue.main.async {
            self.audioLevels = self.resampleArray(frequencyData, targetCount: 50)
        }
        
        // Create audio analysis
        let analysis = AudioAnalysis(
            timestamp: Date(),
            frequencyData: frequencyData,
            amplitudeData: amplitudeData
        )
        
        // Publish analysis
        DispatchQueue.main.async {
            self.environmentAnalysis = analysis
        }
    }
    
    /// Process audio for noise cancellation
    /// - Parameters:
    ///   - buffer: The audio buffer to process
    ///   - sampleRate: The sample rate of the audio
    private func processForNoiseCancellation(_ buffer: AVAudioPCMBuffer, sampleRate: Float) {
        guard let soundGenerator = soundGenerator,
              let currentSoundscape = currentSoundscape else { return }
        
        // Generate counter-sound based on input and soundscape
        let counterSound = soundGenerator.generateCounterSound(
            for: buffer,
            soundscape: currentSoundscape,
            sampleRate: sampleRate
        )
        
        // Update counter-sound levels for visualization
        DispatchQueue.main.async {
            self.counterSoundLevels = self.resampleArray(counterSound, targetCount: 50)
        }
        
        // Play the counter-sound
        playCounterSound(counterSound, sampleRate: sampleRate)
    }
    
    /// Extract amplitude data from an audio buffer
    /// - Parameter buffer: The audio buffer
    /// - Returns: Array of amplitude values
    private func extractAmplitudeData(from buffer: AVAudioPCMBuffer) -> [Float] {
        guard let channelData = buffer.floatChannelData?[0] else {
            return []
        }
        
        let frameCount = Int(buffer.frameLength)
        let stride = max(1, frameCount / 100) // Sample at most 100 points
        
        var amplitudes: [Float] = []
        
        for i in stride(from: 0, to: frameCount, by: stride) {
            let sample = abs(channelData[i])
            amplitudes.append(sample)
        }
        
        return amplitudes
    }
    
    /// Play a counter-sound through the audio engine
    /// - Parameters:
    ///   - counterSound: The counter-sound data
    ///   - sampleRate: The sample rate
    private func playCounterSound(_ counterSound: [Float], sampleRate: Float) {
        guard let playerNode = playerNode else { return }
        
        // Create a buffer for the counter-sound
        let format = AVAudioFormat(
            commonFormat: .pcmFormatFloat32,
            sampleRate: Double(sampleRate),
            channels: 1,
            interleaved: false
        )
        
        guard let format = format,
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(counterSound.count)) else {
            return
        }
        
        buffer.frameLength = AVAudioFrameCount(counterSound.count)
        
        // Copy counter-sound data to buffer
        let channelData = buffer.floatChannelData?[0]
        for i in 0..<counterSound.count {
            channelData?[i] = counterSound[i]
        }
        
        // Schedule buffer for playback
        playerNode.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
        
        // Start playback if not already playing
        if !playerNode.isPlaying {
            playerNode.play()
        }
    }
    
    /// Resample an array to a target size
    /// - Parameters:
    ///   - array: The source array
    ///   - targetCount: The desired size
    /// - Returns: The resampled array
    private func resampleArray(_ array: [Float], targetCount: Int) -> [Float] {
        guard array.count > 0, targetCount > 0 else { return [] }
        
        if array.count == targetCount {
            return array
        }
        
        var result = [Float](repeating: 0, count: targetCount)
        let step = Float(array.count) / Float(targetCount)
        
        for i in 0..<targetCount {
            let index = min(Int(Float(i) * step), array.count - 1)
            result[i] = array[index]
        }
        
        return result
    }
    
    // MARK: - Public Control Methods
    
    /// Start audio processing with a specific soundscape
    /// - Parameter soundscape: The soundscape to use
    func startAudioProcessing(with soundscape: Soundscape) {
        guard let audioEngine = audioEngine, !isProcessing else { return }
        
        currentSoundscape = soundscape
        
        do {
            try audioEngine.start()
            isProcessing = true
        } catch {
            print("Failed to start audio processing: \(error.localizedDescription)")
        }
    }
    
    /// Stop audio processing
    func stopAudioProcessing() {
        guard isProcessing else { return }
        
        audioEngine?.stop()
        isProcessing = false
        currentSoundscape = nil
        
        // Reset visualization data
        audioLevels = Array(repeating: 0, count: 50)
        counterSoundLevels = Array(repeating: 0, count: 50)
    }
    
    /// Pause audio processing
    func pauseAudioProcessing() {
        guard isProcessing else { return }
        
        playerNode?.pause()
    }
    
    /// Resume audio processing
    func resumeAudioProcessing() {
        guard isProcessing else { return }
        
        playerNode?.play()
    }
    
    /// Start environment analysis
    func startEnvironmentAnalysis() {
        guard let audioEngine = audioEngine, !isAnalyzing else { return }
        
        do {
            if !audioEngine.isRunning {
                try audioEngine.start()
            }
            
            isAnalyzing = true
            
            // Set up timer for periodic analysis updates
            analysisTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
                // This timer ensures we get regular updates even if audio is quiet
                self?.updateAnalysis()
            }
        } catch {
            print("Failed to start environment analysis: \(error.localizedDescription)")
        }
    }
    
    /// Stop environment analysis
    func stopEnvironmentAnalysis() {
        guard isAnalyzing else { return }
        
        isAnalyzing = false
        analysisTimer?.invalidate()
        analysisTimer = nil
        
        if !isProcessing {
            audioEngine?.stop()
        }
    }
    
    /// Update the current analysis (called by timer)
    private func updateAnalysis() {
        // This method is intentionally empty as the actual analysis
        // happens in the audio tap callback, but we keep the timer
        // to ensure regular UI updates even when audio is quiet
    }
}

/// Represents the result of audio analysis
struct AudioAnalysis {
    /// When the analysis was performed
    let timestamp: Date
    
    /// The frequency spectrum data
    let frequencyData: [Float]
    
    /// The amplitude data
    let amplitudeData: [Float]
}

