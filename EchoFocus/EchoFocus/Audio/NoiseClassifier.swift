import Foundation
import Accelerate

/// Classifies noise types based on audio analysis
class NoiseClassifier {
    // MARK: - Private Properties
    
    /// Frequency ranges for different noise types
    private let noiseFrequencyRanges: [NoiseType: (min: Float, max: Float)] = [
        .speech: (300, 3000),
        .traffic: (50, 500),
        .construction: (100, 2000),
        .music: (80, 10000),
        .typing: (1000, 8000),
        .crowd: (200, 3500),
        .nature: (100, 2000),
        .mechanical: (50, 5000)
    ]
    
    /// Frequency patterns for different noise types
    private let noisePatterns: [NoiseType: [Float]] = [
        // These are simplified patterns - in a real app, these would be more sophisticated
        .speech: [0.1, 0.3, 0.8, 0.9, 0.7, 0.5, 0.3, 0.2, 0.1],
        .traffic: [0.9, 0.8, 0.6, 0.4, 0.3, 0.2, 0.1, 0.1, 0.1],
        .construction: [0.7, 0.8, 0.9, 0.7, 0.6, 0.5, 0.4, 0.3, 0.2],
        .music: [0.5, 0.6, 0.7, 0.8, 0.7, 0.6, 0.5, 0.4, 0.3],
        .typing: [0.1, 0.2, 0.3, 0.4, 0.6, 0.8, 0.7, 0.5, 0.3],
        .crowd: [0.3, 0.5, 0.7, 0.9, 0.8, 0.7, 0.6, 0.4, 0.2],
        .nature: [0.4, 0.5, 0.6, 0.5, 0.4, 0.3, 0.2, 0.1, 0.1],
        .mechanical: [0.6, 0.7, 0.8, 0.7, 0.6, 0.5, 0.4, 0.3, 0.2]
    ]
    
    // MARK: - Classification Methods
    
    /// Classify noise types from frequency data
    /// - Parameters:
    ///   - frequencyData: The frequency spectrum data
    ///   - sampleRate: The sample rate of the audio
    /// - Returns: Array of detected noise types with confidence scores
    func classifyNoise(frequencyData: [Float], sampleRate: Float) -> [(type: NoiseType, confidence: Float)] {
        // Extract features from the frequency data
        let features = extractFeatures(from: frequencyData)
        
        // Calculate confidence scores for each noise type
        var results: [(type: NoiseType, confidence: Float)] = []
        
        for noiseType in NoiseType.allCases where noiseType != .unknown {
            let confidence = calculateConfidence(for: noiseType, with: features)
            if confidence > 0.3 { // Only include types with reasonable confidence
                results.append((type: noiseType, confidence: confidence))
            }
        }
        
        // Sort by confidence (highest first)
        results.sort { $0.confidence > $1.confidence }
        
        // If no types were detected with sufficient confidence, add unknown
        if results.isEmpty {
            results.append((type: .unknown, confidence: 1.0))
        }
        
        return results
    }
    
    /// Extract features from frequency data
    /// - Parameter frequencyData: The frequency spectrum data
    /// - Returns: Dictionary of features
    private func extractFeatures(from frequencyData: [Float]) -> [String: Float] {
        var features: [String: Float] = [:]
        
        // Calculate basic statistics
        var mean: Float = 0
        vDSP_meanv(frequencyData, 1, &mean, vDSP_Length(frequencyData.count))
        features["mean"] = mean
        
        var max: Float = 0
        vDSP_maxv(frequencyData, 1, &max, vDSP_Length(frequencyData.count))
        features["max"] = max
        
        // Calculate energy in different frequency bands
        let bandSize = frequencyData.count / 10
        for i in 0..<10 {
            let start = i * bandSize
            let end = min(start + bandSize, frequencyData.count)
            
            if start < end {
                let bandData = Array(frequencyData[start..<end])
                var bandEnergy: Float = 0
                vDSP_measqv(bandData, 1, &bandEnergy, vDSP_Length(bandData.count))
                features["band_\(i)_energy"] = bandEnergy
            }
        }
        
        // Calculate spectral centroid
        var weightedSum: Float = 0
        var sum: Float = 0
        
        for (i, magnitude) in frequencyData.enumerated() {
            weightedSum += Float(i) * magnitude
            sum += magnitude
        }
        
        let centroid = sum > 0 ? weightedSum / sum : 0
        features["spectral_centroid"] = centroid
        
        // Calculate spectral flatness
        let geometricMean = calculateGeometricMean(frequencyData)
        let arithmeticMean = mean
        
        let flatness = arithmeticMean > 0 ? geometricMean / arithmeticMean : 0
        features["spectral_flatness"] = flatness
        
        return features
    }
    
    /// Calculate geometric mean of an array
    /// - Parameter array: The input array
    /// - Returns: The geometric mean
    private func calculateGeometricMean(_ array: [Float]) -> Float {
        // Avoid log of zero by adding a small value
        let safeArray = array.map { max($0, 1e-6) }
        
        // Calculate log of each value
        let logValues = safeArray.map { log($0) }
        
        // Calculate mean of log values
        let logMean = logValues.reduce(0, +) / Float(logValues.count)
        
        // Return exp of the log mean
        return exp(logMean)
    }
    
    /// Calculate confidence score for a noise type
    /// - Parameters:
    ///   - noiseType: The noise type to check
    ///   - features: The extracted features
    /// - Returns: Confidence score (0-1)
    private func calculateConfidence(for noiseType: NoiseType, with features: [String: Float]) -> Float {
        // This is a simplified implementation
        // In a real app, this would use more sophisticated pattern matching or ML
        
        var confidence: Float = 0
        
        // Check if spectral centroid is in the expected range for this noise type
        if let range = noiseFrequencyRanges[noiseType],
           let centroid = features["spectral_centroid"] {
            
            let normalizedCentroid = centroid / Float(features.count)
            let expectedMin = range.min / 20000 // Normalize to 0-1 range
            let expectedMax = range.max / 20000 // Normalize to 0-1 range
            
            if normalizedCentroid >= expectedMin && normalizedCentroid <= expectedMax {
                confidence += 0.3
            }
        }
        
        // Check if energy distribution matches the expected pattern
        if let pattern = noisePatterns[noiseType] {
            var patternMatch: Float = 0
            
            for i in 0..<min(9, pattern.count) {
                if let bandEnergy = features["band_\(i)_energy"] {
                    let normalizedEnergy = bandEnergy / (features["max"] ?? 1)
                    let difference = abs(normalizedEnergy - pattern[i])
                    patternMatch += 1 - difference
                }
            }
            
            confidence += 0.7 * (patternMatch / Float(min(9, pattern.count)))
        }
        
        return confidence
    }
}

