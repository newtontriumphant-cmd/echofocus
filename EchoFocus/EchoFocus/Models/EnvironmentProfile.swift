import Foundation
import AVFoundation

/// Represents the analysis of the user's audio environment
struct EnvironmentProfile: Identifiable, Codable {
    /// Unique identifier for the environment profile
    let id: UUID
    
    /// The timestamp when this profile was created
    let timestamp: Date
    
    /// The overall noise level of the environment
    let noiseLevel: NoiseLevel
    
    /// The dominant noise types detected in the environment
    let dominantNoiseTypes: [NoiseType]
    
    /// The frequency spectrum analysis of the environment
    let frequencySpectrum: FrequencySpectrum
    
    /// Recommended soundscapes for this environment
    var recommendedSoundscapeTypes: [SoundscapeType] {
        // Logic to determine recommended soundscapes based on environment
        switch noiseLevel {
        case .quiet:
            return [.ambient, .nature]
        case .moderate:
            return [.whitePink, .nature]
        case .loud:
            return [.whitePink, .brown]
        case .extreme:
            return [.brown, .active]
        }
    }
    
    /// Initialize a new environment profile
    /// - Parameters:
    ///   - id: Unique identifier (defaults to a new UUID)
    ///   - timestamp: When the profile was created (defaults to now)
    ///   - noiseLevel: The overall noise level
    ///   - dominantNoiseTypes: The main types of noise detected
    ///   - frequencySpectrum: The frequency analysis data
    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        noiseLevel: NoiseLevel,
        dominantNoiseTypes: [NoiseType],
        frequencySpectrum: FrequencySpectrum
    ) {
        self.id = id
        self.timestamp = timestamp
        self.noiseLevel = noiseLevel
        self.dominantNoiseTypes = dominantNoiseTypes
        self.frequencySpectrum = frequencySpectrum
    }
    
    /// Create an environment profile from audio analysis data
    /// - Parameter analysis: The raw audio analysis data
    init(from analysis: AudioAnalysis) {
        // Convert the audio analysis into an environment profile
        self.id = UUID()
        self.timestamp = Date()
        
        // Determine noise level from average amplitude
        let avgAmplitude = analysis.amplitudeData.reduce(0, +) / Float(analysis.amplitudeData.count)
        self.noiseLevel = NoiseLevel.from(amplitude: avgAmplitude)
        
        // Determine dominant noise types from frequency patterns
        self.dominantNoiseTypes = NoiseType.detect(from: analysis.frequencyData)
        
        // Create frequency spectrum from analysis data
        self.frequencySpectrum = FrequencySpectrum(
            lowFrequencies: analysis.frequencyData[0..<10].map { $0 },
            midFrequencies: analysis.frequencyData[10..<30].map { $0 },
            highFrequencies: analysis.frequencyData[30..<50].map { $0 }
        )
    }
}

/// The overall noise level in the environment
enum NoiseLevel: String, Codable, CaseIterable {
    case quiet = "Quiet"
    case moderate = "Moderate"
    case loud = "Loud"
    case extreme = "Extreme"
    
    /// Determine noise level from audio amplitude
    /// - Parameter amplitude: The average amplitude value (0.0-1.0)
    /// - Returns: The corresponding noise level
    static func from(amplitude: Float) -> NoiseLevel {
        switch amplitude {
        case 0.0..<0.2:
            return .quiet
        case 0.2..<0.5:
            return .moderate
        case 0.5..<0.8:
            return .loud
        default:
            return .extreme
        }
    }
    
    /// Get the color associated with this noise level
    var color: String {
        switch self {
        case .quiet:
            return "green"
        case .moderate:
            return "blue"
        case .loud:
            return "orange"
        case .extreme:
            return "red"
        }
    }
    
    /// Get a description of this noise level
    var description: String {
        switch self {
        case .quiet:
            return "Low ambient noise, minimal distractions"
        case .moderate:
            return "Some background noise, occasional distractions"
        case .loud:
            return "Significant background noise, frequent distractions"
        case .extreme:
            return "Very loud environment, constant distractions"
        }
    }
}

/// Types of noise that can be detected in the environment
enum NoiseType: String, Codable, CaseIterable {
    case speech = "Speech"
    case traffic = "Traffic"
    case construction = "Construction"
    case music = "Music"
    case typing = "Typing"
    case crowd = "Crowd"
    case nature = "Nature"
    case mechanical = "Mechanical"
    case unknown = "Unknown"
    
    /// Detect noise types from frequency data
    /// - Parameter frequencyData: The frequency spectrum data
    /// - Returns: Array of detected noise types
    static func detect(from frequencyData: [Float]) -> [NoiseType] {
        // This is a simplified implementation
        // In a real app, this would use more sophisticated pattern recognition
        
        var detectedTypes: [NoiseType] = []
        
        // Simple heuristics for noise detection
        let lowFreqAvg = frequencyData[0..<10].reduce(0, +) / 10
        let midFreqAvg = frequencyData[10..<30].reduce(0, +) / 20
        let highFreqAvg = frequencyData[30..<50].reduce(0, +) / 20
        
        // Speech typically has strong mid frequencies
        if midFreqAvg > lowFreqAvg && midFreqAvg > highFreqAvg {
            detectedTypes.append(.speech)
        }
        
        // Traffic and construction have strong low frequencies
        if lowFreqAvg > midFreqAvg && lowFreqAvg > highFreqAvg {
            if lowFreqAvg > 0.7 {
                detectedTypes.append(.construction)
            } else {
                detectedTypes.append(.traffic)
            }
        }
        
        // Typing and mechanical noises have distinct high frequency patterns
        if highFreqAvg > 0.3 {
            detectedTypes.append(.typing)
        }
        
        // If we couldn't determine a specific type, add unknown
        if detectedTypes.isEmpty {
            detectedTypes.append(.unknown)
        }
        
        return detectedTypes
    }
    
    /// Get an icon name for this noise type
    var iconName: String {
        switch self {
        case .speech:
            return "person.wave.2"
        case .traffic:
            return "car"
        case .construction:
            return "hammer"
        case .music:
            return "music.note"
        case .typing:
            return "keyboard"
        case .crowd:
            return "person.3"
        case .nature:
            return "leaf"
        case .mechanical:
            return "gear"
        case .unknown:
            return "questionmark"
        }
    }
}

/// Represents the frequency spectrum of the audio environment
struct FrequencySpectrum: Codable {
    /// Low frequency band data (20-250Hz)
    let lowFrequencies: [Float]
    
    /// Mid frequency band data (250-2000Hz)
    let midFrequencies: [Float]
    
    /// High frequency band data (2000-20000Hz)
    let highFrequencies: [Float]
    
    /// Get all frequency data as a single array
    var allFrequencies: [Float] {
        lowFrequencies + midFrequencies + highFrequencies
    }
    
    /// Get the dominant frequency range
    var dominantRange: FrequencyRange {
        let lowAvg = lowFrequencies.reduce(0, +) / Float(lowFrequencies.count)
        let midAvg = midFrequencies.reduce(0, +) / Float(midFrequencies.count)
        let highAvg = highFrequencies.reduce(0, +) / Float(highFrequencies.count)
        
        if lowAvg > midAvg && lowAvg > highAvg {
            return .low
        } else if midAvg > lowAvg && midAvg > highAvg {
            return .mid
        } else {
            return .high
        }
    }
}

/// Frequency ranges for audio analysis
enum FrequencyRange: String, Codable {
    case low = "Low"
    case mid = "Mid"
    case high = "High"
    
    /// Get the human-readable description of this frequency range
    var description: String {
        switch self {
        case .low:
            return "20-250 Hz"
        case .mid:
            return "250-2000 Hz"
        case .high:
            return "2000-20000 Hz"
        }
    }
}

